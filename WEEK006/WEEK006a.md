# Week 6a: Every Line and Every Step in GDB

This is the second notebook of [Week 6](WEEK006.md), *Gates: Building Everything from NAND and Choosing with a Multiplexer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 5a](../WEEK005/WEEK005a.md) has stopped. There you also find the source code of `gates`, and the way into `gdb`.

#### Step 72 of 358, line 121: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e04514e8 <main.main_Xor+12>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514eb     <main.main_Xor+15>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e04514e8` and is now `0x7ff7e04514eb`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 358, line 122: `mov ecx, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x7ff7e04514eb <main.main_Xor+15>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ee     <main.main_Xor+18>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514eb` and is now `0x7ff7e04514ee`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 358, line 123: `call Nand`

*third gate*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ee <main.main_Xor+18>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514f3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514f3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514ee` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `f3 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514f3`.

#### Step 75 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514f3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514f3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514f3     <main.main_Xor+23>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514f3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514f3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `f3 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 78 of 358, line 124: `mov ecx, edx`

*load the second result*

```text
(gdb) x/i $rip
=> 0x7ff7e04514f3 <main.main_Xor+23>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514f5     <main.main_Xor+25>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514f3` and is now `0x7ff7e04514f5`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 358, line 125: `call Nand`

*the fourth gate makes XOR*

```text
(gdb) x/i $rip
=> 0x7ff7e04514f5 <main.main_Xor+25>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514fa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514fa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514f5` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `fa 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514fa`.

#### Step 80 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514fa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514fa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514fa     <main.main_Xor+30>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514fa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514fa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `fa 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 358, line 126: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514fa <main.main_Xor+30>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ff    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514ff`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514fa` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ff 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514ff`.

#### Step 84 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ff
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 85 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ff
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ff
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ff
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ff    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000000
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 89 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ff     <main.main_Next>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514ff`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514ff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ff 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 90 of 358, line 128: `lea rcx, [Text_End]`

*load address of the new line*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ff <main.main_Next>:    lea    rcx,[rip+0x1b24]        # 0x7ff7e045302a <Text_End>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451506     <main.main_Next+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7e045302a     140702596280362        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e045302a` goes into `rcx`. This is the address of `Text_End`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e045302a`. `rip` was `0x7ff7e04514ff` and is now `0x7ff7e0451506`. The instruction is 7 bytes long (`48 8d 0d 24 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 358, line 129: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451506 <main.main_Next+7>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045150b     <main.main_Next+12>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x7fef78           8384376                cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rcx` was `0x7ff7e045302a` and is now `0x5ffda0`. `r10` was `0x5ffa3f` and is now `0x7fef78`. `r11` was `0x5ffc70` and is now `0x5ffca0`. `rip` was `0x7ff7e0451506` and is now `0x7ff7e045150b`. The instruction is 5 bytes long (`e8 75 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 358, line 130: `xor r12d, 1`

*change b*

```text
(gdb) x/i $rip
=> 0x7ff7e045150b <main.main_Next+12>:    xor    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045150f     <main.main_Next+16>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x7fef78           8384376                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7e045150b` and is now `0x7ff7e045150f`. The instruction is 4 bytes long (`41 83 f4 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 358, line 131: `jnz .main_Inputs`

*repeat if b is 1 now*

```text
(gdb) x/i $rip
=> 0x7ff7e045150f <main.main_Next+16>:    jne    0x7ff7e0451487 <main.main_Inputs>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451487     <main.main_Inputs>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x7fef78           8384376                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Inputs`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e045150f` and is now `0x7ff7e0451487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 358, line 90: `lea rcx, [Text_Inputs]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e0451487 <main.main_Inputs>:    lea    rcx,[rip+0x1b8c]        # 0x7ff7e045301a <Text_Inputs>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045148e     <main.main_Inputs+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e045301a     140702596280346        r10 0x7fef78           8384376                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e045301a` goes into `rcx`. This is the address of `Text_Inputs`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7e045301a`. `rip` was `0x7ff7e0451487` and is now `0x7ff7e045148e`. The instruction is 7 bytes long (`48 8d 0d 8c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 358, line 91: `mov edx, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e045148e <main.main_Inputs+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451490     <main.main_Inputs+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7e045301a     140702596280346        r10 0x7fef78           8384376                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7e045148e` and is now `0x7ff7e0451490`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 358, line 92: `mov r8d, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e0451490 <main.main_Inputs+9>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x1                1                    * rip    0x7ff7e0451493     <main.main_Inputs+1…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7e045301a     140702596280346        r10 0x7fef78           8384376                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `1`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff7e0451490` and is now `0x7ff7e0451493`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 358, line 93: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7e0451493 <main.main_Inputs+12>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451498     <main.main_Nand>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x6`. `rcx` was `0x7ff7e045301a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r10` was `0x7fef78` and is now `0x5ffa6f`. `rip` was `0x7ff7e0451493` and is now `0x7ff7e0451498`. The instruction is 5 bytes long (`e8 e8 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 358, line 95: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e0451498 <main.main_Nand>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045149a     <main.main_Nand+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `6`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x7ff7e0451498` and is now `0x7ff7e045149a`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 358, line 96: `mov ecx, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e045149a <main.main_Nand+2>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045149d     <main.main_Nand+5>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffda0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x1`. `rip` was `0x7ff7e045149a` and is now `0x7ff7e045149d`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 358, line 97: `call Nand`

*one gate*

```text
(gdb) x/i $rip
=> 0x7ff7e045149d <main.main_Nand+5>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514a2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e045149d` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `a2 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514a2`.

#### Step 101 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514a2    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514a2     <main.main_Nand+10>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514a2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514a2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `a2 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 104 of 358, line 98: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x7ff7e04514a2 <main.main_Nand+10>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514a5     <main.main_Nand+13>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514a2` and is now `0x7ff7e04514a5`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 358, line 99: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514a5 <main.main_Nand+13>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514aa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514a5` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `aa 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514aa`.

#### Step 106 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 107 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe58
0x5ffe30:    0x0000000000000000    0x0000000000000001
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514aa
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x5ffa6f` and is now `0x5ffa3f`. `r11` was `0x5ffca0` and is now `0x5ffc70`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 110 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514aa    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 111 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514aa     <main.main_And>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `aa 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 112 of 358, line 101: `mov eax, r13d`

*load the result of NAND*

```text
(gdb) x/i $rip
=> 0x7ff7e04514aa <main.main_And>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ad     <main.main_And+3>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `5`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rip` was `0x7ff7e04514aa` and is now `0x7ff7e04514ad`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 358, line 102: `mov ecx, r13d`

*load it again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ad <main.main_And+3>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514b0     <main.main_And+6>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffd70`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x1`. `rip` was `0x7ff7e04514ad` and is now `0x7ff7e04514b0`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 358, line 103: `call Nand`

*a second gate turns it around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514b0 <main.main_And+6>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514b5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514b0` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `b5 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514b5`.

#### Step 115 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514b5    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514b5     <main.main_And+11>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514b5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `b5 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 118 of 358, line 104: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514b5 <main.main_And+11>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ba    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514ba`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514b5` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ba 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514ba`.

#### Step 119 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 120 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514ba
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514ba    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 124 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514ba     <main.main_Or>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514ba`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ba 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 125 of 358, line 106: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514ba <main.main_Or>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514bc     <main.main_Or+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x7ff7e04514ba` and is now `0x7ff7e04514bc`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 358, line 107: `mov ecx, ebx`

*load a again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514bc <main.main_Or+2>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514be     <main.main_Or+4>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x0`. `rip` was `0x7ff7e04514bc` and is now `0x7ff7e04514be`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 358, line 108: `call Nand`

*turn a around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514be <main.main_Or+4>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514c3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514be` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c3 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514c3`.

#### Step 128 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514c3    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c3     <main.main_Or+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514c3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `c3 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 131 of 358, line 109: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c3 <main.main_Or+9>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c5     <main.main_Or+11>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7e04514c3` and is now `0x7ff7e04514c5`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 358, line 110: `mov eax, r12d`

*load b*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c5 <main.main_Or+11>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514c8     <main.main_Or+14>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514c5` and is now `0x7ff7e04514c8`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 358, line 111: `mov ecx, r12d`

*load b again*

```text
(gdb) x/i $rip
=> 0x7ff7e04514c8 <main.main_Or+14>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514cb     <main.main_Or+17>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff7e04514c8` and is now `0x7ff7e04514cb`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 358, line 112: `call Nand`

*turn b around*

```text
(gdb) x/i $rip
=> 0x7ff7e04514cb <main.main_Or+17>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514d0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514cb` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `d0 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514d0`.

#### Step 135 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d0    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d0     <main.main_Or+22>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514d0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514d0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `d0 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 138 of 358, line 113: `mov ecx, edx`

*load the turned a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d0 <main.main_Or+22>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d2     <main.main_Or+24>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e04514d0` and is now `0x7ff7e04514d2`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 358, line 114: `call Nand`

*the third gate makes OR*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d2 <main.main_Or+24>:    call   0x7ff7e0451450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451450     <Nand.Nand_Start>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514d7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514d2` and is now `0x7ff7e0451450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `d7 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514d7`.

#### Step 140 of 358, line 49: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff7e0451450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451452     <Nand.Nand_Start+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7e0451450` and is now `0x7ff7e0451452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 358, line 50: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff7e0451452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451455     <Nand.Nand_Start+5>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514d7    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7e0451452` and is now `0x7ff7e0451455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 358, line 51: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e0451455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514d7     <main.main_Or+29>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514d7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e0451455` and is now `0x7ff7e04514d7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `d7 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 143 of 358, line 115: `call Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e04514d7 <main.main_Or+29>:    call   0x7ff7e0451456 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451456     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514dc    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e04514dc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e04514d7` and is now `0x7ff7e0451456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `dc 14 45 e0 f7 7f 00 00`. As a number that is `0x7ff7e04514dc`.

#### Step 144 of 358, line 63: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451456 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145a     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7e0451456` and is now `0x7ff7e045145a`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 145 of 358, line 64: `mov edx, eax`

*load the bit*

```text
(gdb) x/i $rip
=> 0x7ff7e045145a <Show.Show_Push_Registers+4>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045145c     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e045145a` and is now `0x7ff7e045145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 358, line 65: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7e045145c <Show.Show_Push_Registers+6>:    lea    rcx,[rip+0x1bc0]        # 0x7ff7e0453023 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451463     <Show.Show_Push_Reg…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7e0453023     140702596280355        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e0453023` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e0453023`. `rip` was `0x7ff7e045145c` and is now `0x7ff7e0451463`. The instruction is 7 bytes long (`48 8d 0d c0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 358, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e0451463 <Show.Show_Push_Registers+13>:    call   0x7ff7e0452680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e0451468     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000001
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000000003e    0x00007ff7e04514dc
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x7ff7e0453023` and is now `0x5ffd70`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff7e0451463` and is now `0x7ff7e0451468`. The instruction is 5 bytes long (`e8 18 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 148 of 358, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e0451468 <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e045146c     <Show.Show_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7e04514dc    0x00007ff7e0457040
0x5ffe58:    0x0000000000000000    0x0000000000000001
0x5ffe68:    0x0000000000002042    0x00000000007fdef0
0x5ffe78:    0x0000000000000001    0x00007ff7e0457040
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7e0451468` and is now `0x7ff7e045146c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 149 of 358, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e045146c <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514dc     <main.main_Xor>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e04514dc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7e045146c` and is now `0x7ff7e04514dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `dc 14 45 e0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 150 of 358, line 117: `mov eax, ebx`

*load a*

```text
(gdb) x/i $rip
=> 0x7ff7e04514dc <main.main_Xor>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e04514de     <main.main_Xor+2>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e0457048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde70           8380016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e0457040    0x0000000000000000
0x5ffe60:    0x0000000000000001    0x0000000000002042
0x5ffe70:    0x00000000007fdef0    0x0000000000000001
0x5ffe80:    0x00007ff7e0457040    0x00007ff7e04510c9
(gdb) x/44xb 0x7ff7e0453000
0x7ff7e0453000 <__data_start__>:    0x61    0x20    0x20    0x62    0x20    0x20    0x6e    0x61
0x7ff7e0453008 <__data_start__+8>:    0x6e    0x64    0x20    0x61    0x6e    0x64    0x20    0x20
0x7ff7e0453010 <__data_start__+16>:    0x6f    0x72    0x20    0x20    0x20    0x78    0x6f    0x72
0x7ff7e0453018 <__data_start__+24>:    0x0a    0x00    0x25    0x64    0x20    0x20    0x25    0x64
0x7ff7e0453020 <Text_Inputs+6>:    0x20    0x20    0x00    0x25    0x64    0x20    0x20    0x20
0x7ff7e0453028 <Text_Bit+5>:    0x20    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `5`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rip` was `0x7ff7e04514dc` and is now `0x7ff7e04514de`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 72 to 150 of the 358 steps of `gates`.** You find all of them in the extra book [05-gates.pdf](../textbook/steps/05-gates.pdf).

---

[Back to Week 6](WEEK006.md)
