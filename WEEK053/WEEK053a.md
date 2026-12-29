# Week 53a: Every Line and Every Step in GDB

This is the second notebook of [Week 53](WEEK053.md), *Build Your Own Heap: Taking Back, Holes and What Games Do*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 52a](../WEEK052/WEEK052a.md) has stopped. There you also find the source code of `pieces`, and the way into `gdb`.

#### Step 37 of 614, line 80: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d2431476 <Give.Give_Start+15>:    lea    r11,[rip+0x5cb3]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243147d     <Give.Give_Look>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `r11`.
- **Registers:**  `r11` was `0x5ffc60` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d2431476` and is now `0x7ff7d243147d`. The instruction is 7 bytes long (`4c 8d 1d b3 5c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 614, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x7ff7d243147d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431482     <Give.Give_Look+5>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. It calculates `rax+0x8` and gets `0x7ff7d2437038`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243147d` and is now `0x7ff7d2431482`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437038`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 39 of 614, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff7d2431482 <Give.Give_Look+5>:    je     0x7ff7d2431489 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431484     <Give.Give_Look+7>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d2431482` and is now `0x7ff7d2431484`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 614, line 84: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431484 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431487     <Give.Give_Look+10>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 256 (in hex `0x100`), with `r10`, which holds 64 (in hex `0x40`). Secretly it subtracts: 256 − 64 = 192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431484` and is now `0x7ff7d2431487`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 41 of 614, line 85: `jae .Give_Found`

*yes, take it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431487 <Give.Give_Look+10>:    jae    0x7ff7d2431494 <Give.Give_Found>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431494     <Give.Give_Found>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Found`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7d2431487` and is now `0x7ff7d2431494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 614, line 93: `mov r11, [rax+Piece.size]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431494 <Give.Give_Found>:    mov    r11,QWORD PTR [rax]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431497     <Give.Give_Found+3>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x100              256                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It copies 8 bytes from the memory at `[rax+Piece.size]` into `r11`. The number is 256 (in hex `0x100`). Before, `r11` held `0x7ff7d2437130`. That old number is gone now. The memory at `[rax+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `r11` was `0x7ff7d2437130` and is now `0x100`. `rip` was `0x7ff7d2431494` and is now `0x7ff7d2431497`. The instruction is 3 bytes long (`4c 8b 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 43 of 614, line 94: `sub r11, r10`

*how much is left over?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431497 <Give.Give_Found+3>:    sub    r11,r10
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243149a     <Give.Give_Found+6>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `r11` held 256 (in hex `0x100`). `r10` holds 64 (in hex `0x40`). The processor calculates 256 − 64 = 192 and puts the result into `r11`.
- **Registers:**  `r11` was `0x100` and is now `0xc0`. `rip` was `0x7ff7d2431497` and is now `0x7ff7d243149a`. The instruction is 3 bytes long (`4d 29 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 614, line 95: `cmp r11, SMALLEST`

*is it worth a cut?*

```text
(gdb) x/i $rip
=> 0x7ff7d243149a <Give.Give_Found+6>:    cmp    r11,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243149e     <Give.Give_Found+10>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `r11`, which holds 192 (in hex `0xc0`), with the number 32 (in hex `0x20`). Secretly it subtracts: 192 − 32 = 160. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243149a` and is now `0x7ff7d243149e`. The instruction is 4 bytes long (`49 83 fb 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 614, line 96: `jb .Give_Take`

*no, take all of it*

```text
(gdb) x/i $rip
=> 0x7ff7d243149e <Give.Give_Found+10>:    jb     0x7ff7d24314b0 <Give.Give_Take>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a0     <Give.Give_Found+12>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d243149e` and is now `0x7ff7d24314a0`. The instruction is 2 bytes long (`72 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 614, line 97: `mov [rax+Piece.size], r10`

*the first part is the room*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a0 <Give.Give_Found+12>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a3     <Give.Give_Found+15>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It copies 8 bytes from `r10` into the memory at `[rax+Piece.size]`. The number is 64 (in hex `0x40`). Before, the memory at `[rax+Piece.size]` held 256 (in hex `0x100`). That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7d24314a0` and is now `0x7ff7d24314a3`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437030` were `00 01 00 00 00 00 00 00` and are now `40 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 64 (in hex `0x40`).

#### Step 47 of 614, line 98: `mov [rax+r10+Piece.size], r11`

*the second part is a new piece*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a3 <Give.Give_Found+15>:    mov    QWORD PTR [rax+r10*1],r11
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a7     <Give.Give_Found+19>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10` and gets `0x7ff7d2437070`. It copies 8 bytes from `r11` into the memory at `[rax+r10+Piece.size]`. The number is 192 (in hex `0xc0`). Before, the memory at `[rax+r10+Piece.size]` held `0`. That old number is gone now. `r11` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7d24314a3` and is now `0x7ff7d24314a7`. The instruction is 4 bytes long (`4e 89 1c 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437070` were `00 00 00 00 00 00 00 00` and are now `c0 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 192 (in hex `0xc0`).

#### Step 48 of 614, line 99: `mov qword [rax+r10+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a7 <Give.Give_Found+19>:    mov    QWORD PTR [rax+r10*1+0x8],0x1
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314b0     <Give.Give_Take>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10+0x8` and gets `0x7ff7d2437078`. It puts the number `1` into the memory at `[rax+r10+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+r10+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d24314a7` and is now `0x7ff7d24314b0`. The instruction is 9 bytes long (`4a c7 44 10 08 01 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437078` were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 49 of 614, line 101: `mov qword [rax+Piece.free], 0`

*the piece is used now*

```text
(gdb) x/i $rip
=> 0x7ff7d24314b0 <Give.Give_Take>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314b8     <Give.Give_Take+8>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. It calculates `rax+0x8` and gets `0x7ff7d2437038`. It puts the number `0` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d24314b0` and is now `0x7ff7d24314b8`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437038` were `01 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 50 of 614, line 102: `add rax, Piece_size`

*the room begins behind the header*

```text
(gdb) x/i $rip
=> 0x7ff7d24314b8 <Give.Give_Take+8>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314bc     <Give.Give_Take+12>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243156a    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rax` held `0x7ff7d2437030`. The processor calculates 0x7ff7d2437030 + 16 = 0x7ff7d2437040 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff7d2437030` and is now `0x7ff7d2437040`. `rip` was `0x7ff7d24314b8` and is now `0x7ff7d24314bc`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 614, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d24314bc <Give.Give_Take+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243156a     <main+31>
  rbx 0x7ff7d2437140     140702361284928        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d243156a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff7d24314bc` and is now `0x7ff7d243156a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `6a 15 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 614, line 188: `mov rbx, rax`

*keep room 0*

```text
(gdb) x/i $rip
=> 0x7ff7d243156a <main+31>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243156d     <main+34>
* rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ff7d2437040`. Before, `rbx` held `0x7ff7d2437140`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7d2437140` and is now `0x7ff7d2437040`. `rip` was `0x7ff7d243156a` and is now `0x7ff7d243156d`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 614, line 189: `call Show_Pieces`

*show all pieces*

```text
(gdb) x/i $rip
=> 0x7ff7d243156d <main+34>:    call   0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314fa     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d2431572    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d2431572`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d243156d` and is now `0x7ff7d24314fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `72 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2431572`.

#### Step 54 of 614, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314fb     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number `0x7ff7d2437040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff7d24314fa` and is now `0x7ff7d24314fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `40 70 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2437040`.

#### Step 55 of 614, line 147: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314ff     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff7d24314fb` and is now `0x7ff7d24314ff`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 56 of 614, line 148: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff7d24314ff <Show_Pieces.Show_Pieces_Push_Registers+5>:    lea    rbx,[rip+0x5b2a]        # 0x7ff7d2437030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437040` and is now `0x7ff7d2437030`. `rip` was `0x7ff7d24314ff` and is now `0x7ff7d2431506`. The instruction is 7 bytes long (`48 8d 1d 2a 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437040     140702361284672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
* rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 64 (in hex `0x40`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x40`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 58 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x40               64                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437040`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437040` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x28               40                   * r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held 64 (in hex `0x40`). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x40` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. It calculates `rbx+0x8` and gets `0x7ff7d2437038`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437038`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 61 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x28` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                   * r8  0x23               35                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x00000000006cc248
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 35 (in hex `0x23`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x23`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x6`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0x40` and is now `0x10000`. `r8` was `0x23` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `r10` was `0x23` and is now `0x5ff830`. `r11` was `0xc0` and is now `0x5ffc60`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. `rbx` held `0x7ff7d2437030`. The memory at `[rbx+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x7ff7d2437030 + 64 = 0x7ff7d2437070 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437030` and is now `0x7ff7d2437070`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 66 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x6` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d2437070`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437070 − 0x7ff7d2437130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 614, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d2431539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d2431539` and is now `0x7ff7d2431506`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
* rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 192 (in hex `0xc0`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0xc0`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 70 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437130` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784              * r10 0x23               35                     cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5ff830`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ff830` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. It calculates `rbx+0x8` and gets `0x7ff7d2437078`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437078`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 73 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x2d               45                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0xc0               192                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 45 (in hex `0x2d`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2d`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2d` and is now `0x7`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0xc0` and is now `0x10000`. `r8` was `0x2d` and is now `0x7ffffffffffffffc`. `r10` was `0x23` and is now `0x5ff830`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. `rbx` held `0x7ff7d2437070`. The memory at `[rbx+Piece.size]` holds 192 (in hex `0xc0`). The processor calculates 0x7ff7d2437070 + 192 = 0x7ff7d2437130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437070` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 78 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x7` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d2437130`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437130 − 0x7ff7d2437130 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 614, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d2431539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243153b     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d2431539` and is now `0x7ff7d243153b`. The instruction is 2 bytes long (`72 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 614, line 162: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d243153b <Show_Pieces.Show_Pieces_Next+53>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431540     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd60`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0xa`. `rip` was `0x7ff7d243153b` and is now `0x7ff7d2431540`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 614, line 163: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff7d2431540 <Show_Pieces.Show_Pieces_Next+58>:    call   0x7ff7d24328b0 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431545     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912      * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d2437130` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdc0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ff830` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7d2431540` and is now `0x7ff7d2431545`. The instruction is 5 bytes long (`e8 6b 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 614, line 165: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431545 <Show_Pieces.Show_Pieces_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431549     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431572
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 32 = 6290992 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe30`. `rip` was `0x7ff7d2431545` and is now `0x7ff7d2431549`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 84 of 614, line 166: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d2431549 <Show_Pieces.Show_Pieces_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243154a     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d2431572    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d2437040`. Then `rsp` becomes 8 larger: `0x5ffe30` becomes `0x5ffe38`.
- **Registers:**  `rbx` was `0x7ff7d2437130` and is now `0x7ff7d2437040`. `rsp` was `0x5ffe30` and is now `0x5ffe38`. `rip` was `0x7ff7d2431549` and is now `0x7ff7d243154a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe30`. There stood `40 70 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 614, line 167: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d243154a <Show_Pieces.Show_Pieces_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431572     <main+39>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d2431572`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff7d243154a` and is now `0x7ff7d2431572`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `72 15 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 614, line 190: `mov ecx, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431572 <main+39>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431577     <main+44>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x14`. `rip` was `0x7ff7d2431572` and is now `0x7ff7d2431577`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 614, line 191: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff7d2431577 <main+44>:    call   0x7ff7d2431467 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431467     <Give.Give_Start>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d243157c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d2431577` and is now `0x7ff7d2431467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `7c 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d243157c`.

#### Step 88 of 614, line 77: `lea r10d, [rcx+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x7ff7d2431467 <Give.Give_Start>:    lea    r10d,[rcx+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243146b     <Give.Give_Start+4>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                   * r10 0x33               51                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 20 (in hex `0x14`). The result 51 (in hex `0x33`) goes into `r10d`.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x33`. `rip` was `0x7ff7d2431467` and is now `0x7ff7d243146b`. The instruction is 4 bytes long (`44 8d 51 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 614, line 78: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff7d243146b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243146f     <Give.Give_Start+8>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                   * r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0011 0011 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0011 0000 result = 48`
- **Registers:**  `r10` was `0x33` and is now `0x30`. `rip` was `0x7ff7d243146b` and is now `0x7ff7d243146f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 614, line 79: `lea rax, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243146f <Give.Give_Start+8>:    lea    rax,[rip+0x5bba]        # 0x7ff7d2437030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431476     <Give.Give_Start+15>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437030` goes into `rax`.
- **Registers:**  `rax` was `0xa` and is now `0x7ff7d2437030`. `rip` was `0x7ff7d243146f` and is now `0x7ff7d2431476`. The instruction is 7 bytes long (`48 8d 05 ba 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 614, line 80: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d2431476 <Give.Give_Start+15>:    lea    r11,[rip+0x5cb3]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243147d     <Give.Give_Look>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `r11`.
- **Registers:**  `r11` was `0x5ffc60` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d2431476` and is now `0x7ff7d243147d`. The instruction is 7 bytes long (`4c 8d 1d b3 5c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 614, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x7ff7d243147d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431482     <Give.Give_Look+5>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. It calculates `rax+0x8` and gets `0x7ff7d2437038`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243147d` and is now `0x7ff7d2431482`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437038`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 93 of 614, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff7d2431482 <Give.Give_Look+5>:    je     0x7ff7d2431489 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437030     140702361284656        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431489     <Give.Give_Next>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7d2431482` and is now `0x7ff7d2431489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 614, line 87: `add rax, [rax+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431489 <Give.Give_Next>:    add    rax,QWORD PTR [rax]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243148c     <Give.Give_Next+3>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. `rax` held `0x7ff7d2437030`. The memory at `[rax+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x7ff7d2437030 + 64 = 0x7ff7d2437070 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff7d2437030` and is now `0x7ff7d2437070`. `rip` was `0x7ff7d2431489` and is now `0x7ff7d243148c`. The instruction is 3 bytes long (`48 03 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 95 of 614, line 88: `cmp rax, r11`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff7d243148c <Give.Give_Next+3>:    cmp    rax,r11
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243148f     <Give.Give_Next+6>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x283              [ CF SF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rax`, which holds `0x7ff7d2437070`, with `r11`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437070 − 0x7ff7d2437130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243148c` and is now `0x7ff7d243148f`. The instruction is 3 bytes long (`4c 39 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 614, line 89: `jb .Give_Look`

*no, look at it*

```text
(gdb) x/i $rip
=> 0x7ff7d243148f <Give.Give_Next+6>:    jb     0x7ff7d243147d <Give.Give_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243147d     <Give.Give_Look>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x283              [ CF SF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d243148f` and is now `0x7ff7d243147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 614, line 82: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x7ff7d243147d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431482     <Give.Give_Look+5>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070`. It calculates `rax+0x8` and gets `0x7ff7d2437078`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243147d` and is now `0x7ff7d2431482`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437078`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 98 of 614, line 83: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff7d2431482 <Give.Give_Look+5>:    je     0x7ff7d2431489 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431484     <Give.Give_Look+7>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d2431482` and is now `0x7ff7d2431484`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 614, line 84: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431484 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431487     <Give.Give_Look+10>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 192 (in hex `0xc0`), with `r10`, which holds 48 (in hex `0x30`). Secretly it subtracts: 192 − 48 = 144. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431484` and is now `0x7ff7d2431487`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 100 of 614, line 85: `jae .Give_Found`

*yes, take it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431487 <Give.Give_Look+10>:    jae    0x7ff7d2431494 <Give.Give_Found>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431494     <Give.Give_Found>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7d2437130     140702361284912        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Found`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7d2431487` and is now `0x7ff7d2431494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 614, line 93: `mov r11, [rax+Piece.size]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431494 <Give.Give_Found>:    mov    r11,QWORD PTR [rax]
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431497     <Give.Give_Found+3>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                * r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. It copies 8 bytes from the memory at `[rax+Piece.size]` into `r11`. The number is 192 (in hex `0xc0`). Before, `r11` held `0x7ff7d2437130`. That old number is gone now. The memory at `[rax+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `r11` was `0x7ff7d2437130` and is now `0xc0`. `rip` was `0x7ff7d2431494` and is now `0x7ff7d2431497`. The instruction is 3 bytes long (`4c 8b 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `c0 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 192 (in hex `0xc0`).

#### Step 102 of 614, line 94: `sub r11, r10`

*how much is left over?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431497 <Give.Give_Found+3>:    sub    r11,r10
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243149a     <Give.Give_Found+6>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `r11` held 192 (in hex `0xc0`). `r10` holds 48 (in hex `0x30`). The processor calculates 192 − 48 = 144 and puts the result into `r11`.
- **Registers:**  `r11` was `0xc0` and is now `0x90`. `rip` was `0x7ff7d2431497` and is now `0x7ff7d243149a`. The instruction is 3 bytes long (`4d 29 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 614, line 95: `cmp r11, SMALLEST`

*is it worth a cut?*

```text
(gdb) x/i $rip
=> 0x7ff7d243149a <Give.Give_Found+6>:    cmp    r11,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243149e     <Give.Give_Found+10>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `r11`, which holds 144 (in hex `0x90`), with the number 32 (in hex `0x20`). Secretly it subtracts: 144 − 32 = 112. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d243149a` and is now `0x7ff7d243149e`. The instruction is 4 bytes long (`49 83 fb 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 614, line 96: `jb .Give_Take`

*no, take all of it*

```text
(gdb) x/i $rip
=> 0x7ff7d243149e <Give.Give_Found+10>:    jb     0x7ff7d24314b0 <Give.Give_Take>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a0     <Give.Give_Found+12>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d243149e` and is now `0x7ff7d24314a0`. The instruction is 2 bytes long (`72 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 614, line 97: `mov [rax+Piece.size], r10`

*the first part is the room*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a0 <Give.Give_Found+12>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a3     <Give.Give_Found+15>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. It copies 8 bytes from `r10` into the memory at `[rax+Piece.size]`. The number is 48 (in hex `0x30`). Before, the memory at `[rax+Piece.size]` held 192 (in hex `0xc0`). That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7d24314a0` and is now `0x7ff7d24314a3`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437070` were `c0 00 00 00 00 00 00 00` and are now `30 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 48 (in hex `0x30`).

#### Step 106 of 614, line 98: `mov [rax+r10+Piece.size], r11`

*the second part is a new piece*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a3 <Give.Give_Found+15>:    mov    QWORD PTR [rax+r10*1],r11
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314a7     <Give.Give_Found+19>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070` and `r10` holds 48 (in hex `0x30`). It calculates `rax+r10` and gets `0x7ff7d24370a0`. It copies 8 bytes from `r11` into the memory at `[rax+r10+Piece.size]`. The number is 144 (in hex `0x90`). Before, the memory at `[rax+r10+Piece.size]` held `0`. That old number is gone now. `r11` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7d24314a3` and is now `0x7ff7d24314a7`. The instruction is 4 bytes long (`4e 89 1c 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d24370a0` were `00 00 00 00 00 00 00 00` and are now `90 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 144 (in hex `0x90`).

#### Step 107 of 614, line 99: `mov qword [rax+r10+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x7ff7d24314a7 <Give.Give_Found+19>:    mov    QWORD PTR [rax+r10*1+0x8],0x1
(gdb) x/8xb 0x7ff7d24370a8
0x7ff7d24370a8 <Block+120>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314b0     <Give.Give_Take>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d24370a8
0x7ff7d24370a8 <Block+120>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070` and `r10` holds 48 (in hex `0x30`). It calculates `rax+r10+0x8` and gets `0x7ff7d24370a8`. It puts the number `1` into the memory at `[rax+r10+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+r10+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d24314a7` and is now `0x7ff7d24314b0`. The instruction is 9 bytes long (`4a c7 44 10 08 01 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d24370a8` were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 108 of 614, line 101: `mov qword [rax+Piece.free], 0`

*the piece is used now*

```text
(gdb) x/i $rip
=> 0x7ff7d24314b0 <Give.Give_Take>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437070     140702361284720        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314b8     <Give.Give_Take+8>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d2437070`. It calculates `rax+0x8` and gets `0x7ff7d2437078`. It puts the number `0` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7d24314b0` and is now `0x7ff7d24314b8`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7d2437078` were `01 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 109 of 614, line 102: `add rax, Piece_size`

*the room begins behind the header*

```text
(gdb) x/i $rip
=> 0x7ff7d24314b8 <Give.Give_Take+8>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314bc     <Give.Give_Take+12>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d243157c    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rax` held `0x7ff7d2437070`. The processor calculates 0x7ff7d2437070 + 16 = 0x7ff7d2437080 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff7d2437070` and is now `0x7ff7d2437080`. `rip` was `0x7ff7d24314b8` and is now `0x7ff7d24314bc`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 614, line 103: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d24314bc <Give.Give_Take+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243157c     <main+49>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d243157c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff7d24314bc` and is now `0x7ff7d243157c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `7c 15 43 d2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 614, line 192: `mov r12, rax`

*keep room 1*

```text
(gdb) x/i $rip
=> 0x7ff7d243157c <main+49>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243157f     <main+52>
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x00000000006c8ad0    0x0000000000000001
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x7ff7d2437080`. Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff7d2437080`. `rip` was `0x7ff7d243157c` and is now `0x7ff7d243157f`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 614, line 193: `call Show_Pieces`

*show all pieces*

```text
(gdb) x/i $rip
=> 0x7ff7d243157f <main+52>:    call   0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314fa     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff7d2431584    0x000000000000002f
0x5ffe48:    0x00007ffd15f29327    0x00007ff7d2437140
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000000    0x00000000006c8ad0
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d2431584`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7d243157f` and is now `0x7ff7d24314fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `84 15 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2431584`.

#### Step 113 of 614, line 146: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314fb     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d2437140    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number `0x7ff7d2437040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff7d24314fa` and is now `0x7ff7d24314fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `40 70 43 d2 f7 7f 00 00`. As a number that is `0x7ff7d2437040`.

#### Step 114 of 614, line 147: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d24314fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d24314ff     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437040     140702361284672        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff7d24314fb` and is now `0x7ff7d24314ff`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 115 of 614, line 148: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff7d24314ff <Show_Pieces.Show_Pieces_Push_Registers+5>:    lea    rbx,[rip+0x5b2a]        # 0x7ff7d2437030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437040` and is now `0x7ff7d2437030`. `rip` was `0x7ff7d24314ff` and is now `0x7ff7d2431506`. The instruction is 7 bytes long (`48 8d 1d 2a 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437080     140702361284736        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
* rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 64 (in hex `0x40`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x40`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 117 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x30               48                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437080`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437080` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x14               20                   * r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held 48 (in hex `0x30`). That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x30` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437038
0x7ff7d2437038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. It calculates `rbx+0x8` and gets `0x7ff7d2437038`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437038`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 120 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x14` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                   * r8  0x23               35                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656        r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x40               64                     r11 0x90               144                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x00000000000000c0
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 35 (in hex `0x23`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x23`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437030     140702361284656      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x6`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0x40` and is now `0x10000`. `r8` was `0x23` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `r10` was `0x23` and is now `0x5ff830`. `r11` was `0x90` and is now `0x5ffc60`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 124 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437030
0x7ff7d2437030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437030`. That is the address: `0x7ff7d2437030`. `rbx` held `0x7ff7d2437030`. The memory at `[rbx+Piece.size]` holds 64 (in hex `0x40`). The processor calculates 0x7ff7d2437030 + 64 = 0x7ff7d2437070 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437030` and is now `0x7ff7d2437070`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437030`: `40 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 64 (in hex `0x40`).

#### Step 125 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x6` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d2437070`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437070 − 0x7ff7d2437130 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 614, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d2431539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d2431539` and is now `0x7ff7d2431506`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 48 (in hex `0x30`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x30`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `30 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 48 (in hex `0x30`).

#### Step 129 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437130` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784              * r10 0x23               35                     cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5ff830`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ff830` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437078
0x7ff7d2437078 <Block+72>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. It calculates `rbx+0x8` and gets `0x7ff7d2437078`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437078`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 132 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so it copies 35 (in hex `0x23`) from `r10d` into `eax`.
- **Registers:**  `rax` was `0x2d` and is now `0x23`. `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                   * r8  0x23               35                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x30               48                     r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000040
0x5ffe20:    0x0000000000000023    0x0000000000000001
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 35 (in hex `0x23`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x23`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437070     140702361284720        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x6`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0x30` and is now `0x10000`. `r8` was `0x23` and is now `0x7ffffffffffffffc`. `r10` was `0x23` and is now `0x5ff830`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2437070
0x7ff7d2437070 <Block+64>:    0x30    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d2437070`. That is the address: `0x7ff7d2437070`. `rbx` held `0x7ff7d2437070`. The memory at `[rbx+Piece.size]` holds 48 (in hex `0x30`). The processor calculates 0x7ff7d2437070 + 48 = 0x7ff7d24370a0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d2437070` and is now `0x7ff7d24370a0`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d2437070`: `30 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 48 (in hex `0x30`).

#### Step 137 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x6` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d24370a0`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d24370a0 − 0x7ff7d2437130 = -144. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 614, line 161: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d2431539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431506     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Pieces_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d2431539` and is now `0x7ff7d2431506`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 614, line 150: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7d2431506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431509     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d24370a0`. That is the address: `0x7ff7d24370a0`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 144 (in hex `0x90`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x90`. `rip` was `0x7ff7d2431506` and is now `0x7ff7d2431509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d24370a0`: `90 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 144 (in hex `0x90`).

#### Step 141 of 614, line 151: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff7d2431509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243150e     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd2437130`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d2437130` and is now `0x2d`. `rip` was `0x7ff7d2431509` and is now `0x7ff7d243150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 614, line 152: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff7d243150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431514     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffd60           6290784              * r10 0x23               35                     cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5ff830`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x5ff830` and is now `0x23`. `rip` was `0x7ff7d243150e` and is now `0x7ff7d2431514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 614, line 153: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff7d2431514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff7d24370a8
0x7ff7d24370a8 <Block+120>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431519     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d24370a8
0x7ff7d24370a8 <Block+120>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d24370a0`. It calculates `rbx+0x8` and gets `0x7ff7d24370a8`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431514` and is now `0x7ff7d2431519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d24370a8`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 144 of 614, line 154: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243151d     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd60           6290784                r10 0x23               35                     cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x7ff7d2431519` and is now `0x7ff7d243151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 614, line 155: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d243151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff7d2433000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431524     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2433000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0x7ff7d2433000`. `rip` was `0x7ff7d243151d` and is now `0x7ff7d2431524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 614, line 156: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d2431524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x2d               45                   * rip    0x7ff7d2431527     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7d2433000     140702361268224        r10 0x23               35                     cs     0x33               51
  rdx 0x90               144                    r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000030
0x5ffe20:    0x0000000000000023    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 45 (in hex `0x2d`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2d`. `rip` was `0x7ff7d2431524` and is now `0x7ff7d2431527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 614, line 157: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d2431527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff7d2432720 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152c     <Show_Pieces.Show_P…
  rbx 0x7ff7d24370a0     140702361284768        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000090
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2d` and is now `0x7`. `rcx` was `0x7ff7d2433000` and is now `0x5ffd60`. `rdx` was `0x90` and is now `0x10000`. `r8` was `0x2d` and is now `0x7ffffffffffffffc`. `r10` was `0x23` and is now `0x5ff830`. `rip` was `0x7ff7d2431527` and is now `0x7ff7d243152c`. The instruction is 5 bytes long (`e8 f4 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 148 of 614, line 158: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff7d243152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d243152f     <Show_Pieces.Show_P…
* rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000090
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d24370a0
0x7ff7d24370a0 <Block+112>:    0x90    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7d24370a0`. That is the address: `0x7ff7d24370a0`. `rbx` held `0x7ff7d24370a0`. The memory at `[rbx+Piece.size]` holds 144 (in hex `0x90`). The processor calculates 0x7ff7d24370a0 + 144 = 0x7ff7d2437130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7d24370a0` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152c` and is now `0x7ff7d243152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d24370a0`: `90 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 144 (in hex `0x90`).

#### Step 149 of 614, line 159: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff7d243152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff7d2437130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431536     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000090
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d2437130` goes into `rax`.
- **Registers:**  `rax` was `0x7` and is now `0x7ff7d2437130`. `rip` was `0x7ff7d243152f` and is now `0x7ff7d2431536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 614, line 160: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7d2431536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d2437130     140702361284912        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d2431539     <Show_Pieces.Show_P…
  rbx 0x7ff7d2437130     140702361284912        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff7d2437080     140702361284736        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6c8ad0           7113424                es     0x2b               43
  rbp 0x7ff7d2437148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6c8a60           7113312                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7d2437148    0x0000000000000090
0x5ffe20:    0x000000000000002d    0x0000000000002042
0x5ffe30:    0x00007ff7d2437040    0x00007ff7d2431584
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
(gdb) x/8xb 0x7ff7d2433000
0x7ff7d2433000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7d2437130`, with `rax`, which holds `0x7ff7d2437130`. Secretly it subtracts: 0x7ff7d2437130 − 0x7ff7d2437130 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d2431536` and is now `0x7ff7d2431539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `holes.asm`: the source code

```nasm
;
; FILE: holes.asm
;
; DESCRIPTION:
; Enough free memory, but no room.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece
Text:
  db        "address of the last room: %d", 10, 0               ; last line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes two holes and asks for a large room.
;
; @details Both holes together would be large enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 100                                            ; load the size
  call      Give                                                ; ask for a room
  mov       r15, rax                                            ; keep room 4
  call      Show_Pieces                                         ; show all pieces
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r15d                                           ; load the address
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                   | **What it does**                                             |
| -------- | ------------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                            | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                           | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SIZE equ 256`                             | It gives a number a name: `SIZE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `SMALLEST equ 32`                          | It gives a number a name: `SMALLEST` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `struc Piece`                              | It begins the plan of a thing with several fields, called `Piece`. It makes no bytes. NASM only counts the distances of the fields. |
| 23       | `.size:`                                   | A name for this place inside the data.                       |
| 24       | `resq 1`                                   | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 25       | `.free:`                                   | A name for this place inside the data.                       |
| 26       | `resq 1`                                   | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                                 | The plan ends here. NASM now also knows `Piece_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Form:`                                    | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 35       | `db "[%d%c] ", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Text:`                                    | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 37       | `db "address of the last room: %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 43       | `section .bss`                             | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 44       | `alignb 16`                                | It leaves bytes empty until the address is divisible by 16.  |
| 45       | `Block:`                                   | A name for the memory that follows. In the code, `Block` is the address of its first byte, and `[Block]` is what lies there. |
| 46       | `resb SIZE`                                | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 52       | `section .text`                            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 62       | `Start_Heap:`                              | The function `Start_Heap` begins here. What it does: Makes one free piece out of the whole block. |
| 63       | `.Start_Heap_Write:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Heap_Write`. |
| 64       | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov qword [rax+Piece.size], SIZE`         | It copies the number `SIZE` (that is 256) into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 66       | `mov qword [rax+Piece.free], 1`            | It copies the number 1 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 67       | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `Give:`                                    | The function `Give` begins here. What it does: Searches the first free piece that is large enough. |
| 78       | `.Give_Start:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Start`. |
| 79       | `lea r10d, [rcx+Piece_size+15]`            | It works out the address in `rcx` plus the address of `Piece_size` plus 15 and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `and r10d, ~15`                            | It keeps the bits of `r10d` where the number `~15` also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 81       | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `lea r11, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `.Give_Look:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Look`. |
| 84       | `cmp qword [rax+Piece.free], 0`            | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `je .Give_Next`                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Give_Next`. If no, it simply goes on with the next line. |
| 86       | `cmp [rax+Piece.size], r10`                | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes) with the number in `r10`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `jae .Give_Found`                          | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Give_Found`. If no, it simply goes on with the next line. |
| 88       | `.Give_Next:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Next`. |
| 89       | `add rax, [rax+Piece.size]`                | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 90       | `cmp rax, r11`                             | It compares the number in `rax` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 91       | `jb .Give_Look`                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Look`. If no, it simply goes on with the next line. |
| 92       | `xor eax, eax`                             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 93       | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `.Give_Found:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Found`. |
| 95       | `mov r11, [rax+Piece.size]`                | It goes to the memory at the address in `rax` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r11`. The memory keeps its number. The old number in `r11` is gone. No flag changes. |
| 96       | `sub r11, r10`                             | It subtracts the number in `r10` from `r11` (8 bytes). The difference stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 97       | `cmp r11, SMALLEST`                        | It compares the number in `r11` (8 bytes) with the number `SMALLEST` (that is 32). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 98       | `jb .Give_Take`                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Give_Take`. If no, it simply goes on with the next line. |
| 99       | `mov [rax+Piece.size], r10`                | It copies the number in `r10` into the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 100      | `mov [rax+r10+Piece.size], r11`            | It copies the number in `r11` into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.size` (8 bytes). The old number there is gone. No flag changes. |
| 101      | `mov qword [rax+r10+Piece.free], 1`        | It copies the number 1 into the memory at the address in `rax` plus `r10` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 102      | `.Give_Take:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Give_Take`. |
| 103      | `mov qword [rax+Piece.free], 0`            | It copies the number 0 into the memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 104      | `add rax, Piece_size`                      | It adds the number `Piece_size` (the bytes of one whole `Piece`) to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 105      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 115      | `Take_Back:`                               | The function `Take_Back` begins here. What it does: Makes a piece free and glues free neighbors together. |
| 116      | `.Take_Back_Free:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Free`. |
| 117      | `mov qword [rcx-Piece_size+Piece.free], 1` | It copies the number 1 into the memory at the address in `rcx` minus the address of `Piece_size` plus the distance of the field `Piece.free` (8 bytes). The old number there is gone. No flag changes. |
| 118      | `lea rax, [Block]`                         | It works out the address of `Block` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `lea r11, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `.Take_Back_Look:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Look`. |
| 121      | `mov r10, rax`                             | It copies the number in `rax` into `r10`. `rax` keeps its number, the old number in `r10` is gone. No flag changes. |
| 122      | `add r10, [rax+Piece.size]`                | It adds the number in memory at the address in `rax` plus the distance of the field `Piece.size` to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 123      | `cmp r10, r11`                             | It compares the number in `r10` (8 bytes) with the number in `r11`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 124      | `jae .Take_Back_Done`                      | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.Take_Back_Done`. If no, it simply goes on with the next line. |
| 125      | `cmp qword [rax+Piece.free], 0`            | It compares the number in memory at the address in `rax` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .Take_Back_Next`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 127      | `cmp qword [r10+Piece.free], 0`            | It compares the number in memory at the address in `r10` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 128      | `je .Take_Back_Next`                       | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Back_Next`. If no, it simply goes on with the next line. |
| 129      | `mov r10, [r10+Piece.size]`                | It goes to the memory at the address in `r10` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 130      | `add [rax+Piece.size], r10`                | It adds the number in `r10` to the memory at the address in `rax` plus the distance of the field `Piece.size` (8 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 131      | `jmp .Take_Back_Look`                      | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 132      | `.Take_Back_Next:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Next`. |
| 133      | `mov rax, r10`                             | It copies the number in `r10` into `rax`. `r10` keeps its number, the old number in `rax` is gone. No flag changes. |
| 134      | `jmp .Take_Back_Look`                      | It jumps to `.Take_Back_Look`, always, without a question. The program goes on there. No flag changes. |
| 135      | `.Take_Back_Done:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Back_Done`. |
| 136      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 146      | `Show_Pieces:`                             | The function `Show_Pieces` begins here. What it does: Shows the size of all pieces and who is free. |
| 147      | `.Show_Pieces_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Push_Registers`. |
| 148      | `push rbx`                                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 149      | `sub rsp, 32`                              | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 150      | `lea rbx, [Block]`                         | It works out the address of `Block` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 151      | `.Show_Pieces_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Next`. |
| 152      | `mov rdx, [rbx+Piece.size]`                | It goes to the memory at the address in `rbx` plus the distance of the field `Piece.size`, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 153      | `mov eax, '-'`                             | It puts the letter - (code 45) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 154      | `mov r10d, '#'`                            | It puts the letter \# (code 35) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 155      | `cmp qword [rbx+Piece.free], 0`            | It compares the number in memory at the address in `rbx` plus the distance of the field `Piece.free` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 156      | `cmove eax, r10d`                          | It copies the number in `r10d` into `eax`, but only if both numbers were equal (ZF is 1). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 157      | `lea rcx, [Form]`                          | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 158      | `mov r8d, eax`                             | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 159      | `call printf`                              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 160      | `add rbx, [rbx+Piece.size]`                | It adds the number in memory at the address in `rbx` plus the distance of the field `Piece.size` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 161      | `lea rax, [Block+SIZE]`                    | It works out the address of `Block` plus `SIZE` (that is 256) and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 162      | `cmp rbx, rax`                             | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 163      | `jb .Show_Pieces_Next`                     | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Pieces_Next`. If no, it simply goes on with the next line. |
| 164      | `mov ecx, 10`                              | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 165      | `call putchar`                             | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 166      | `.Show_Pieces_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pieces_Pop_Registers`. |
| 167      | `add rsp, 32`                              | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 168      | `pop rbx`                                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 169      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 179      | `main:`                                    | The function `main` begins here. What it does: Makes two holes and asks for a large room. |
| 180      | `.main_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 181      | `push rbx`                                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 182      | `push r12`                                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 183      | `push r13`                                 | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 184      | `push r14`                                 | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 185      | `push r15`                                 | It puts the number in `r15` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 186      | `sub rsp, 32`                              | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 187      | `call Start_Heap`                          | It calls the function `Start_Heap`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Heap`. When `Start_Heap` is done, its `ret` comes back to the next line. What `Start_Heap` does: Makes one free piece out of the whole block. |
| 188      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 189      | `mov ecx, 48`                              | It puts the number 48 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 190      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 191      | `mov rbx, rax`                             | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 192      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 193      | `mov ecx, 48`                              | It puts the number 48 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 194      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 195      | `mov r12, rax`                             | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 196      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 197      | `mov ecx, 48`                              | It puts the number 48 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 198      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 199      | `mov r13, rax`                             | It copies the number in `rax` into `r13`. `rax` keeps its number, the old number in `r13` is gone. No flag changes. |
| 200      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 201      | `mov ecx, 48`                              | It puts the number 48 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 202      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 203      | `mov r14, rax`                             | It copies the number in `rax` into `r14`. `rax` keeps its number, the old number in `r14` is gone. No flag changes. |
| 204      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 205      | `mov rcx, rbx`                             | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 206      | `call Take_Back`                           | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 207      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 208      | `mov rcx, r13`                             | It copies the number in `r13` into `rcx`. `r13` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 209      | `call Take_Back`                           | It calls the function `Take_Back`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Back`. When `Take_Back` is done, its `ret` comes back to the next line. What `Take_Back` does: Makes a piece free and glues free neighbors together. |
| 210      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 211      | `mov ecx, 100`                             | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 212      | `call Give`                                | It calls the function `Give`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Give`. When `Give` is done, its `ret` comes back to the next line. What `Give` does: Searches the first free piece that is large enough. |
| 213      | `mov r15, rax`                             | It copies the number in `rax` into `r15`. `rax` keeps its number, the old number in `r15` is gone. No flag changes. |
| 214      | `call Show_Pieces`                         | It calls the function `Show_Pieces`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Pieces`. When `Show_Pieces` is done, its `ret` comes back to the next line. What `Show_Pieces` does: Shows the size of all pieces and who is free. |
| 215      | `lea rcx, [Text]`                          | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 216      | `mov edx, r15d`                            | It copies the number in `r15d` into `edx`. `r15d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 217      | `call printf`                              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 218      | `.main_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 219      | `xor eax, eax`                             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 220      | `add rsp, 32`                              | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 221      | `pop r15`                                  | It takes the top number from the stack and puts it into `r15`, then `rsp` becomes 8 larger. No flag changes. |
| 222      | `pop r14`                                  | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 223      | `pop r13`                                  | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 224      | `pop r12`                                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 225      | `pop rbx`                                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 226      | `ret`                                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `holes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK053
PS> nasm -f win64 holes.asm
PS> gcc holes.obj -o holes.exe
PS> gdb -q .\holes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6f88f154b in main ()
(gdb) x/i $rip
=> 0x7ff6f88f154b <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 53 holes
```

#### Step 1 of 628, line 181: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f154b <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f154c     <main+1>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6f88f7140    0x00007ff6f88f10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f88f1600
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6f88f7140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6f88f154b` and is now `0x7ff6f88f154c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 71 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f7140`.

#### Step 2 of 628, line 182: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f154c <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f154e     <main+3>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6f88f7140
0x5ffe88:    0x00007ff6f88f10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f88f1600    0x00000000005ffedc
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6f88f154c` and is now `0x7ff6f88f154e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 628, line 183: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f154e <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f1550     <main+5>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000071c420    0x0000000000000001
0x5ffe80:    0x00007ff6f88f7140    0x00007ff6f88f10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f88f1600
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7455776 (in hex `0x71c420`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff6f88f154e` and is now `0x7ff6f88f1550`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `20 c4 71 00 00 00 00 00`. As a number that is 7455776 (in hex `0x71c420`).

#### Step 4 of 628, line 184: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1550 <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f1552     <main+7>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000000    0x000000000071c420
0x5ffe78:    0x0000000000000001    0x00007ff6f88f7140
0x5ffe88:    0x00007ff6f88f10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe70` becomes `0x5ffe68`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff6f88f1550` and is now `0x7ff6f88f1552`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 628, line 185: `push r15`

*push r15 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1552 <main+7>:    push   r15
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f1554     <main+9>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
0x5ffe80:    0x00007ff6f88f7140    0x00007ff6f88f10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe68` becomes `0x5ffe60`. Then the number 7455664 (in hex `0x71c3b0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe60`. `rip` was `0x7ff6f88f1552` and is now `0x7ff6f88f1554`. The instruction is 2 bytes long (`41 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe60`, holds `b0 c3 71 00 00 00 00 00`. As a number that is 7455664 (in hex `0x71c3b0`).

#### Step 6 of 628, line 186: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1554 <main+9>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f1558     <main+13>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 − 32 = 6291008 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe40`. `rip` was `0x7ff6f88f1554` and is now `0x7ff6f88f1558`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 628, line 187: `call Start_Heap`

*begin with one free piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1558 <main+13>:    call   0x7ff6f88f1450 <Start_Heap.Start_Heap_Write>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7270     140698708832880        r8  0x71c470           7455856              * rip    0x7ff6f88f1450     <Start_Heap.Start_H…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f155d    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6f88f155d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Heap`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6f88f1558` and is now `0x7ff6f88f1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `5d 15 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f155d`.

#### Step 8 of 628, line 64: `lea rax, [Block]`

*load address of the block*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1450 <Start_Heap.Start_Heap_Write>:    lea    rax,[rip+0x5bd9]        # 0x7ff6f88f7030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f1457     <Start_Heap.Start_H…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f155d    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f7030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff6f88f7270` and is now `0x7ff6f88f7030`. `rip` was `0x7ff6f88f1450` and is now `0x7ff6f88f1457`. The instruction is 7 bytes long (`48 8d 05 d9 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 628, line 65: `mov qword [rax+Piece.size], SIZE`

*it has all bytes*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1457 <Start_Heap.Start_Heap_Write+7>:    mov    QWORD PTR [rax],0x100
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f145e     <Start_Heap.Start_H…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f155d    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. It puts the number 256 (in hex `0x100`) into the memory at `[rax+Piece.size]`. That fills 8 bytes. Before, the memory at `[rax+Piece.size]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6f88f1457` and is now `0x7ff6f88f145e`. The instruction is 7 bytes long (`48 c7 00 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7030` were `00 00 00 00 00 00 00 00` and are now `00 01 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 256 (in hex `0x100`).

#### Step 10 of 628, line 66: `mov qword [rax+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f145e <Start_Heap.Start_Heap_Write+14>:    mov    QWORD PTR [rax+0x8],0x1
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f1466     <Start_Heap.Start_H…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f155d    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. It calculates `rax+0x8` and gets `0x7ff6f88f7038`. It puts the number `1` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6f88f145e` and is now `0x7ff6f88f1466`. The instruction is 8 bytes long (`48 c7 40 08 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7038` were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 11 of 628, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1466 <Start_Heap.Start_Heap_Write+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f155d     <main+18>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f88f155d`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6f88f1466` and is now `0x7ff6f88f155d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `5d 15 8f f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 12 of 628, line 188: `call Show_Pieces`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f155d <main+18>:    call   0x7ff6f88f14fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f14fa     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f1562    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6f88f1562`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6f88f155d` and is now `0x7ff6f88f14fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `62 15 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f1562`.

#### Step 13 of 628, line 148: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14fa <Show_Pieces.Show_Pieces_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f14fb     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number `0x7ff6f88f7140` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff6f88f14fa` and is now `0x7ff6f88f14fb`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `40 71 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f7140`.

#### Step 14 of 628, line 149: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14fb <Show_Pieces.Show_Pieces_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f14ff     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7140     140698708832576        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff6f88f14fb` and is now `0x7ff6f88f14ff`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 628, line 150: `lea rbx, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14ff <Show_Pieces.Show_Pieces_Push_Registers+5>:    lea    rbx,[rip+0x5b2a]        # 0x7ff6f88f7030 <Block>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f1506     <Show_Pieces.Show_P…
* rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x71c420           7455776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f7030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff6f88f7140` and is now `0x7ff6f88f7030`. `rip` was `0x7ff6f88f14ff` and is now `0x7ff6f88f1506`. The instruction is 7 bytes long (`48 8d 1d 2a 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 628, line 152: `mov rdx, [rbx+Piece.size]`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1506 <Show_Pieces.Show_Pieces_Next>:    mov    rdx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x71c470           7455856              * rip    0x7ff6f88f1509     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
* rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. It copies 8 bytes from the memory at `[rbx+Piece.size]` into `rdx`. The number is 256 (in hex `0x100`). Before, `rdx` held `0x71c420`. That old number is gone now. The memory at `[rbx+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x71c420` and is now `0x100`. `rip` was `0x7ff6f88f1506` and is now `0x7ff6f88f1509`. The instruction is 3 bytes long (`48 8b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 17 of 628, line 153: `mov eax, '-'`

*expect a free piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1509 <Show_Pieces.Show_Pieces_Next+3>:    mov    eax,0x2d
(gdb) stepi
(gdb) info registers
* rax 0x2d               45                     r8  0x71c470           7455856              * rip    0x7ff6f88f150e     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x80283e13b54d     140910328526157        cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 45 (in hex `0x2d`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf88f7030`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6f88f7030` and is now `0x2d`. `rip` was `0x7ff6f88f1509` and is now `0x7ff6f88f150e`. The instruction is 5 bytes long (`b8 2d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 628, line 154: `mov r10d, '#'`

*and this for a used one*

```text
(gdb) x/i $rip
=> 0x7ff6f88f150e <Show_Pieces.Show_Pieces_Next+8>:    mov    r10d,0x23
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x71c470           7455856              * rip    0x7ff6f88f1514     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 35 (in hex `0x23`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x3e13b54d`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x80283e13b54d` and is now `0x23`. `rip` was `0x7ff6f88f150e` and is now `0x7ff6f88f1514`. The instruction is 6 bytes long (`41 ba 23 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 628, line 155: `cmp qword [rbx+Piece.free], 0`

*is it used?*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1514 <Show_Pieces.Show_Pieces_Next+14>:    cmp    QWORD PTR [rbx+0x8],0x0
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x71c470           7455856              * rip    0x7ff6f88f1519     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6f88f7030`. It calculates `rbx+0x8` and gets `0x7ff6f88f7038`. `cmp` compares the memory at `[rbx+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f88f1514` and is now `0x7ff6f88f1519`. The instruction is 5 bytes long (`48 83 7b 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7038`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 20 of 628, line 156: `cmove eax, r10d`

*yes, take the other letter*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1519 <Show_Pieces.Show_Pieces_Next+19>:    cmove  eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x71c470           7455856              * rip    0x7ff6f88f151d     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so it copies nothing and `eax` keeps 45 (in hex `0x2d`).
- **Registers:**  `rip` was `0x7ff6f88f1519` and is now `0x7ff6f88f151d`. The instruction is 4 bytes long (`41 0f 44 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 628, line 157: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6f88f151d <Show_Pieces.Show_Pieces_Next+23>:    lea    rcx,[rip+0x1adc]        # 0x7ff6f88f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x71c470           7455856              * rip    0x7ff6f88f1524     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
* rcx 0x7ff6f88f3000     140698708815872        r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f3000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6f88f3000`. `rip` was `0x7ff6f88f151d` and is now `0x7ff6f88f1524`. The instruction is 7 bytes long (`48 8d 0d dc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 628, line 158: `mov r8d, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1524 <Show_Pieces.Show_Pieces_Next+30>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x2d               45                   * rip    0x7ff6f88f1527     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304        r9  0x71d478           7459960                eflags 0x202              [ IF ]
  rcx 0x7ff6f88f3000     140698708815872        r10 0x23               35                     cs     0x33               51
  rdx 0x100              256                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 45 (in hex `0x2d`). Before, `r8d` held `0x71c470`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x71c470` and is now `0x2d`. `rip` was `0x7ff6f88f1524` and is now `0x7ff6f88f1527`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 628, line 159: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1527 <Show_Pieces.Show_Pieces_Next+33>:    call   0x7ff6f88f2740 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f152c     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7030     140698708832304      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd60           6290784              * r10 0x5ff830           6289456                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2d` and is now `0x7`. `rcx` was `0x7ff6f88f3000` and is now `0x5ffd60`. `rdx` was `0x100` and is now `0x10000`. `r8` was `0x2d` and is now `0x7ffffffffffffffc`. `r9` was `0x71d478` and is now `0x2042`. `r10` was `0x23` and is now `0x5ff830`. `r11` was `0x5ffe88` and is now `0x5ffc60`. `rip` was `0x7ff6f88f1527` and is now `0x7ff6f88f152c`. The instruction is 5 bytes long (`e8 14 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 628, line 160: `add rbx, [rbx+Piece.size]`

*go to the next piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f152c <Show_Pieces.Show_Pieces_Next+38>:    add    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f152f     <Show_Pieces.Show_P…
* rbx 0x7ff6f88f7130     140698708832560        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. `rbx` held `0x7ff6f88f7030`. The memory at `[rbx+Piece.size]` holds 256 (in hex `0x100`). The processor calculates 0x7ff6f88f7030 + 256 = 0x7ff6f88f7130 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6f88f7030` and is now `0x7ff6f88f7130`. `rip` was `0x7ff6f88f152c` and is now `0x7ff6f88f152f`. The instruction is 3 bytes long (`48 03 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 25 of 628, line 161: `lea rax, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff6f88f152f <Show_Pieces.Show_Pieces_Next+41>:    lea    rax,[rip+0x5bfa]        # 0x7ff6f88f7130 <initialized>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6f88f7130     140698708832560        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1536     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f7130` goes into `rax`.
- **Registers:**  `rax` was `0x7` and is now `0x7ff6f88f7130`. `rip` was `0x7ff6f88f152f` and is now `0x7ff6f88f1536`. The instruction is 7 bytes long (`48 8d 05 fa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 628, line 162: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1536 <Show_Pieces.Show_Pieces_Next+48>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7130     140698708832560        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1539     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6f88f7130`, with `rax`, which holds `0x7ff6f88f7130`. Secretly it subtracts: 0x7ff6f88f7130 − 0x7ff6f88f7130 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f88f1536` and is now `0x7ff6f88f1539`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 628, line 163: `jb .Show_Pieces_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1539 <Show_Pieces.Show_Pieces_Next+51>:    jb     0x7ff6f88f1506 <Show_Pieces.Show_Pieces_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7130     140698708832560        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f153b     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd60           6290784                r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6f88f1539` and is now `0x7ff6f88f153b`. The instruction is 2 bytes long (`72 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 628, line 164: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6f88f153b <Show_Pieces.Show_Pieces_Next+53>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7130     140698708832560        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1540     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ff830           6289456                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd60`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd60` and is now `0xa`. `rip` was `0x7ff6f88f153b` and is now `0x7ff6f88f1540`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 628, line 165: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1540 <Show_Pieces.Show_Pieces_Next+58>:    call   0x7ff6f88f28d0 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1545     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560      * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff6f88f7148    0x0000000000000100
0x5ffe20:    0x000000000000002d    0x000000000071d478
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6f88f7130` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdc0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ff830` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff6f88f1540` and is now `0x7ff6f88f1545`. The instruction is 5 bytes long (`e8 8b 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 628, line 167: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1545 <Show_Pieces.Show_Pieces_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1549     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7130     140698708832560        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff6f88f7140    0x00007ff6f88f1562
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 32 = 6290992 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe30`. `rip` was `0x7ff6f88f1545` and is now `0x7ff6f88f1549`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 628, line 168: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1549 <Show_Pieces.Show_Pieces_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f154a     <Show_Pieces.Show_P…
* rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f1562    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6f88f7140`. Then `rsp` becomes 8 larger: `0x5ffe30` becomes `0x5ffe38`.
- **Registers:**  `rbx` was `0x7ff6f88f7130` and is now `0x7ff6f88f7140`. `rsp` was `0x5ffe30` and is now `0x5ffe38`. `rip` was `0x7ff6f88f1549` and is now `0x7ff6f88f154a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe30`. There stood `40 71 8f f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 628, line 169: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6f88f154a <Show_Pieces.Show_Pieces_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1562     <main+23>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f88f1562`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6f88f154a` and is now `0x7ff6f88f1562`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `62 15 8f f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 628, line 189: `mov ecx, 48`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1562 <main+23>:    mov    ecx,0x30
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1567     <main+28>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x30               48                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 48 (in hex `0x30`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x30`. `rip` was `0x7ff6f88f1562` and is now `0x7ff6f88f1567`. The instruction is 5 bytes long (`b9 30 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 628, line 190: `call Give`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1567 <main+28>:    call   0x7ff6f88f1467 <Give.Give_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1467     <Give.Give_Start>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6f88f156c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Give`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6f88f1567` and is now `0x7ff6f88f1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `6c 15 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f156c`.

#### Step 35 of 628, line 79: `lea r10d, [rcx+Piece_size+15]`

*add the header and a rest*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1467 <Give.Give_Start>:    lea    r10d,[rcx+0x1f]
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f146b     <Give.Give_Start+4>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                   * r10 0x4f               79                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rcx` holds 48 (in hex `0x30`). The result 79 (in hex `0x4f`) goes into `r10d`.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x4f`. `rip` was `0x7ff6f88f1467` and is now `0x7ff6f88f146b`. The instruction is 4 bytes long (`44 8d 51 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 628, line 80: `and r10d, ~15`

*round to a multiple of 16*

```text
(gdb) x/i $rip
=> 0x7ff6f88f146b <Give.Give_Start+4>:    and    r10d,0xfffffff0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f146f     <Give.Give_Start+8>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x30               48                   * r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 1111 first1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `r10` was `0x4f` and is now `0x40`. `rip` was `0x7ff6f88f146b` and is now `0x7ff6f88f146f`. The instruction is 4 bytes long (`41 83 e2 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 628, line 81: `lea rax, [Block]`

*begin with the first piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f146f <Give.Give_Start+8>:    lea    rax,[rip+0x5bba]        # 0x7ff6f88f7030 <Block>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1476     <Give.Give_Start+15>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f7030` goes into `rax`.
- **Registers:**  `rax` was `0xa` and is now `0x7ff6f88f7030`. `rip` was `0x7ff6f88f146f` and is now `0x7ff6f88f1476`. The instruction is 7 bytes long (`48 8d 05 ba 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 628, line 82: `lea r11, [Block+SIZE]`

*load address behind the block*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1476 <Give.Give_Start+15>:    lea    r11,[rip+0x5cb3]        # 0x7ff6f88f7130 <initialized>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f147d     <Give.Give_Look>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6f88f7130     140698708832560        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f88f7130` goes into `r11`.
- **Registers:**  `r11` was `0x5ffc60` and is now `0x7ff6f88f7130`. `rip` was `0x7ff6f88f1476` and is now `0x7ff6f88f147d`. The instruction is 7 bytes long (`4c 8d 1d b3 5c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 628, line 84: `cmp qword [rax+Piece.free], 0`

*does somebody use it?*

```text
(gdb) x/i $rip
=> 0x7ff6f88f147d <Give.Give_Look>:    cmp    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1482     <Give.Give_Look+5>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6f88f7130     140698708832560        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. It calculates `rax+0x8` and gets `0x7ff6f88f7038`. `cmp` compares the memory at `[rax+Piece.free]`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f88f147d` and is now `0x7ff6f88f1482`. The instruction is 5 bytes long (`48 83 78 08 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7038`: `01 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 40 of 628, line 85: `je .Give_Next`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1482 <Give.Give_Look+5>:    je     0x7ff6f88f1489 <Give.Give_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1484     <Give.Give_Look+7>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6f88f7130     140698708832560        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6f88f1482` and is now `0x7ff6f88f1484`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 628, line 86: `cmp [rax+Piece.size], r10`

*is it large enough?*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1484 <Give.Give_Look+7>:    cmp    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1487     <Give.Give_Look+10>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6f88f7130     140698708832560        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. `cmp` compares the memory at `[rax+Piece.size]`, which holds 256 (in hex `0x100`), with `r10`, which holds 64 (in hex `0x40`). Secretly it subtracts: 256 − 64 = 192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f88f1484` and is now `0x7ff6f88f1487`. The instruction is 3 bytes long (`4c 39 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 42 of 628, line 87: `jae .Give_Found`

*yes, take it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1487 <Give.Give_Look+10>:    jae    0x7ff6f88f1494 <Give.Give_Found>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1494     <Give.Give_Found>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6f88f7130     140698708832560        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Give_Found`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6f88f1487` and is now `0x7ff6f88f1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 628, line 95: `mov r11, [rax+Piece.size]`

*load its size*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1494 <Give.Give_Found>:    mov    r11,QWORD PTR [rax]
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f1497     <Give.Give_Found+3>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0x100              256                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. It copies 8 bytes from the memory at `[rax+Piece.size]` into `r11`. The number is 256 (in hex `0x100`). Before, `r11` held `0x7ff6f88f7130`. That old number is gone now. The memory at `[rax+Piece.size]` still holds its number, because `mov` only copies.
- **Registers:**  `r11` was `0x7ff6f88f7130` and is now `0x100`. `rip` was `0x7ff6f88f1494` and is now `0x7ff6f88f1497`. The instruction is 3 bytes long (`4c 8b 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f88f7030`: `00 01 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 256 (in hex `0x100`).

#### Step 44 of 628, line 96: `sub r11, r10`

*how much is left over?*

```text
(gdb) x/i $rip
=> 0x7ff6f88f1497 <Give.Give_Found+3>:    sub    r11,r10
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f149a     <Give.Give_Found+6>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                * r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r11` held 256 (in hex `0x100`). `r10` holds 64 (in hex `0x40`). The processor calculates 256 − 64 = 192 and puts the result into `r11`.
- **Registers:**  `r11` was `0x100` and is now `0xc0`. `rip` was `0x7ff6f88f1497` and is now `0x7ff6f88f149a`. The instruction is 3 bytes long (`4d 29 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 628, line 97: `cmp r11, SMALLEST`

*is it worth a cut?*

```text
(gdb) x/i $rip
=> 0x7ff6f88f149a <Give.Give_Found+6>:    cmp    r11,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f149e     <Give.Give_Found+10>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r11`, which holds 192 (in hex `0xc0`), with the number 32 (in hex `0x20`). Secretly it subtracts: 192 − 32 = 160. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f88f149a` and is now `0x7ff6f88f149e`. The instruction is 4 bytes long (`49 83 fb 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 628, line 98: `jb .Give_Take`

*no, take all of it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f149e <Give.Give_Found+10>:    jb     0x7ff6f88f14b0 <Give.Give_Take>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14a0     <Give.Give_Found+12>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6f88f149e` and is now `0x7ff6f88f14a0`. The instruction is 2 bytes long (`72 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 628, line 99: `mov [rax+Piece.size], r10`

*the first part is the room*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14a0 <Give.Give_Found+12>:    mov    QWORD PTR [rax],r10
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x00    0x01    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14a3     <Give.Give_Found+15>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7030
0x7ff6f88f7030 <Block>:    0x40    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. That is the address: `0x7ff6f88f7030`. It copies 8 bytes from `r10` into the memory at `[rax+Piece.size]`. The number is 64 (in hex `0x40`). Before, the memory at `[rax+Piece.size]` held 256 (in hex `0x100`). That old number is gone now. `r10` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6f88f14a0` and is now `0x7ff6f88f14a3`. The instruction is 3 bytes long (`4c 89 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7030` were `00 01 00 00 00 00 00 00` and are now `40 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 64 (in hex `0x40`).

#### Step 48 of 628, line 100: `mov [rax+r10+Piece.size], r11`

*the second part is a new piece*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14a3 <Give.Give_Found+15>:    mov    QWORD PTR [rax+r10*1],r11
(gdb) x/8xb 0x7ff6f88f7070
0x7ff6f88f7070 <Block+64>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14a7     <Give.Give_Found+19>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7070
0x7ff6f88f7070 <Block+64>:    0xc0    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10` and gets `0x7ff6f88f7070`. It copies 8 bytes from `r11` into the memory at `[rax+r10+Piece.size]`. The number is 192 (in hex `0xc0`). Before, the memory at `[rax+r10+Piece.size]` held `0`. That old number is gone now. `r11` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6f88f14a3` and is now `0x7ff6f88f14a7`. The instruction is 4 bytes long (`4e 89 1c 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7070` were `00 00 00 00 00 00 00 00` and are now `c0 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 192 (in hex `0xc0`).

#### Step 49 of 628, line 101: `mov qword [rax+r10+Piece.free], 1`

*nobody uses it*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14a7 <Give.Give_Found+19>:    mov    QWORD PTR [rax+r10*1+0x8],0x1
(gdb) x/8xb 0x7ff6f88f7078
0x7ff6f88f7078 <Block+72>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14b0     <Give.Give_Take>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7078
0x7ff6f88f7078 <Block+72>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030` and `r10` holds 64 (in hex `0x40`). It calculates `rax+r10+0x8` and gets `0x7ff6f88f7078`. It puts the number `1` into the memory at `[rax+r10+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+r10+Piece.free]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6f88f14a7` and is now `0x7ff6f88f14b0`. The instruction is 9 bytes long (`4a c7 44 10 08 01 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7078` were `00 00 00 00 00 00 00 00` and are now `01 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 50 of 628, line 103: `mov qword [rax+Piece.free], 0`

*the piece is used now*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14b0 <Give.Give_Take>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x01    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7030     140698708832304        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14b8     <Give.Give_Take+8>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/8xb 0x7ff6f88f7038
0x7ff6f88f7038 <Block+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6f88f7030`. It calculates `rax+0x8` and gets `0x7ff6f88f7038`. It puts the number `0` into the memory at `[rax+Piece.free]`. That fills 8 bytes. Before, the memory at `[rax+Piece.free]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6f88f14b0` and is now `0x7ff6f88f14b8`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f88f7038` were `01 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 51 of 628, line 104: `add rax, Piece_size`

*the room begins behind the header*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14b8 <Give.Give_Take+8>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x7ff6f88f7040     140698708832320        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14bc     <Give.Give_Take+12>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f156c    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x7ff6f88f7030`. The processor calculates 0x7ff6f88f7030 + 16 = 0x7ff6f88f7040 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff6f88f7030` and is now `0x7ff6f88f7040`. `rip` was `0x7ff6f88f14b8` and is now `0x7ff6f88f14bc`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 628, line 105: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6f88f14bc <Give.Give_Take+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7040     140698708832320        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f156c     <main+33>
  rbx 0x7ff6f88f7140     140698708832576        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f88f156c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6f88f14bc` and is now `0x7ff6f88f156c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `6c 15 8f f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 628, line 191: `mov rbx, rax`

*keep room 0*

```text
(gdb) x/i $rip
=> 0x7ff6f88f156c <main+33>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7040     140698708832320        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f156f     <main+36>
* rbx 0x7ff6f88f7040     140698708832320        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6f88f7140    0x0000000000000001
0x5ffe60:    0x000000000071c3b0    0x0000000000000000
0x5ffe70:    0x000000000071c420    0x0000000000000001
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7ff6f88f7040`. Before, `rbx` held `0x7ff6f88f7140`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6f88f7140` and is now `0x7ff6f88f7040`. `rip` was `0x7ff6f88f156c` and is now `0x7ff6f88f156f`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 628, line 192: `call Show_Pieces`

*show all pieces*

```text
(gdb) x/i $rip
=> 0x7ff6f88f156f <main+36>:    call   0x7ff6f88f14fa <Show_Pieces.Show_Pieces_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f88f7040     140698708832320        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f88f14fa     <Show_Pieces.Show_P…
  rbx 0x7ff6f88f7040     140698708832320        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x40               64                     cs     0x33               51
  rdx 0x10000            65536                  r11 0xc0               192                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x71c420           7455776                es     0x2b               43
  rbp 0x7ff6f88f7148     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71c3b0           7455664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6f88f1574    0x000000000000002e
0x5ffe48:    0x00007ffd15f29327    0x00007ff6f88f7140
0x5ffe58:    0x0000000000000001    0x000000000071c3b0
0x5ffe68:    0x0000000000000000    0x000000000071c420
(gdb) x/38xb 0x7ff6f88f3000
0x7ff6f88f3000 <__data_start__>:    0x5b    0x25    0x64    0x25    0x63    0x5d    0x20    0x00
0x7ff6f88f3008 <Text>:    0x61    0x64    0x64    0x72    0x65    0x73    0x73    0x20
0x7ff6f88f3010 <Text+8>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x6c
0x7ff6f88f3018 <Text+16>:    0x61    0x73    0x74    0x20    0x72    0x6f    0x6f    0x6d
0x7ff6f88f3020 <Text+24>:    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6f88f1574`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Pieces`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6f88f156f` and is now `0x7ff6f88f14fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `74 15 8f f8 f6 7f 00 00`. As a number that is `0x7ff6f88f1574`.

**This page shows the steps 37 to 150 of the 614 steps of `pieces`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

**This page shows the steps 1 to 54 of the 628 steps of `holes`.** You find all of them in the extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf).

---

## More Programs

The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) shows the steps of the other programs of this chapter, too: `arena` (207), `bestfit` (562), `broken` (15), `fixed` (15), `order` (10), `total` (131).

[Back to Week 53](WEEK053.md)
