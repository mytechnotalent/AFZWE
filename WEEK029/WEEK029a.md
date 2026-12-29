# Week 29a: Every Line and Every Step in GDB

This is the second notebook of [Week 29](WEEK029.md), *Bits: Shifts and Several Things in One Number*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 28a](../WEEK028/WEEK028a.md) has stopped. There you also find the source code of `color`, and the way into `gdb`.

#### Step 1 of 24, line 50: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a1411450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411451     <main+1>
  rbx 0x7ff7a1417040     140701539070016        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a14114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7a1417040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7a1411450` and is now `0x7ff7a1411451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 41 a1 f7 7f 00 00`. As a number that is `0x7ff7a1417040`.

#### Step 2 of 24, line 51: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a1411451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411455     <main.main_Pack>
  rbx 0x7ff7a1417040     140701539070016        r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7a1411451` and is now `0x7ff7a1411455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 24, line 53: `mov ebx, RED`

*load red*

```text
(gdb) x/i $rip
=> 0x7ff7a1411455 <main.main_Pack>:    mov    ebx,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a141145a     <main.main_Pack+5>
* rbx 0x3d               61                     r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0xa1417040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7a1417040` and is now `0x3d`. `rip` was `0x7ff7a1411455` and is now `0x7ff7a141145a`. The instruction is 5 bytes long (`bb 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 24, line 54: `shl ebx, 8`

*make room for green*

```text
(gdb) x/i $rip
=> 0x7ff7a141145a <main.main_Pack+5>:    shl    ebx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a141145d     <main.main_Pack+8>
* rbx 0x3d00             15616                  r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0011 1101 before = 610000 0000 0000 0000 0011 1101 0000 0000 after = 15616`
- **Registers:**  `rbx` was `0x3d` and is now `0x3d00`. `rip` was `0x7ff7a141145a` and is now `0x7ff7a141145d`. The instruction is 3 bytes long (`c1 e3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 24, line 55: `or ebx, GREEN`

*put green in*

```text
(gdb) x/i $rip
=> 0x7ff7a141145d <main.main_Pack+8>:    or     ebx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411463     <main.main_Pack+14>
* rbx 0x3dff             15871                  r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0011 1101 0000 0000 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0011 1101 1111 1111 result = 15871`
- **Registers:**  `rbx` was `0x3d00` and is now `0x3dff`. `rip` was `0x7ff7a141145d` and is now `0x7ff7a1411463`. The instruction is 6 bytes long (`81 cb ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 56: `shl ebx, 8`

*make room for blue*

```text
(gdb) x/i $rip
=> 0x7ff7a1411463 <main.main_Pack+14>:    shl    ebx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411466     <main.main_Pack+17>
* rbx 0x3dff00           4062976                r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0011 1101 1111 1111 before = 158710000 0000 0011 1101 1111 1111 0000 0000 after = 4062976`
- **Registers:**  `rbx` was `0x3dff` and is now `0x3dff00`. `rip` was `0x7ff7a1411463` and is now `0x7ff7a1411466`. The instruction is 3 bytes long (`c1 e3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 24, line 57: `or ebx, BLUE`

*put blue in*

```text
(gdb) x/i $rip
=> 0x7ff7a1411466 <main.main_Pack+17>:    or     ebx,0x8b
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a141146c     <main.main_Pack+23>
* rbx 0x3dff8b           4063115                r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0011 1101 1111 1111 0000 0000 first0000 0000 0000 0000 0000 0000 1000 1011 second0000 0000 0011 1101 1111 1111 1000 1011 result = 4063115`
- **Registers:**  `rbx` was `0x3dff00` and is now `0x3dff8b`. `rip` was `0x7ff7a1411466` and is now `0x7ff7a141146c`. The instruction is 6 bytes long (`81 cb 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 24, line 58: `lea rcx, [Text_Color]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a141146c <main.main_Pack+23>:    lea    rcx,[rip+0x1b8d]        # 0x7ff7a1413000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411473     <main.main_Pack+30>
  rbx 0x3dff8b           4063115                r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
* rcx 0x7ff7a1413000     140701539053568        r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a1413000` goes into `rcx`. This is the address of `Text_Color`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7a1413000`. `rip` was `0x7ff7a141146c` and is now `0x7ff7a1411473`. The instruction is 7 bytes long (`48 8d 0d 8d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 24, line 59: `mov edx, ebx`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7a1411473 <main.main_Pack+30>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a1417170     140701539070320        r8  0x7c71e0           8155616              * rip    0x7ff7a1411475     <main.main_Pack+32>
  rbx 0x3dff8b           4063115                r9  0x7c36f8           8140536                eflags 0x206              [ PF IF ]
  rcx 0x7ff7a1413000     140701539053568        r10 0x8bcf7fd88771     153723319388017        cs     0x33               51
* rdx 0x3dff8b           4063115                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a1417040
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 4063115 (in hex `0x3dff8b`). Before, `edx` held `0x7bdef0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7bdef0` and is now `0x3dff8b`. `rip` was `0x7ff7a1411473` and is now `0x7ff7a1411475`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 24, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7a1411475 <main.main_Pack+32>:    call   0x7ff7a1412600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a141147a     <main.main_Unpack>
  rbx 0x3dff8b           4063115              * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7a           6290042                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000003dff8b
0x5ffe70:    0x00000000007c71e0    0x00000000007c36f8
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a1417170` and is now `0xd`. `rcx` was `0x7ff7a1413000` and is now `0x5ffdb0`. `rdx` was `0x3dff8b` and is now `0x10000`. `r8` was `0x7c71e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7c36f8` and is now `0x2042`. `r10` was `0x8bcf7fd88771` and is now `0x5ffa7a`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7a1411475` and is now `0x7ff7a141147a`. The instruction is 5 bytes long (`e8 86 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 24, line 62: `lea rcx, [Text_Green]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a141147a <main.main_Unpack>:    lea    rcx,[rip+0x1b8b]        # 0x7ff7a141300c <Text_Green>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a1411481     <main.main_Unpack+7>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7a141300c     140701539053580        r10 0x5ffa7a           6290042                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000003dff8b
0x5ffe70:    0x00000000007c71e0    0x00000000007c36f8
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a141300c` goes into `rcx`. This is the address of `Text_Green`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7a141300c`. `rip` was `0x7ff7a141147a` and is now `0x7ff7a1411481`. The instruction is 7 bytes long (`48 8d 0d 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 24, line 63: `mov edx, ebx`

*copy the color*

```text
(gdb) x/i $rip
=> 0x7ff7a1411481 <main.main_Unpack+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a1411483     <main.main_Unpack+9>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7a141300c     140701539053580        r10 0x5ffa7a           6290042                cs     0x33               51
* rdx 0x3dff8b           4063115                r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000003dff8b
0x5ffe70:    0x00000000007c71e0    0x00000000007c36f8
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 4063115 (in hex `0x3dff8b`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3dff8b`. `rip` was `0x7ff7a1411481` and is now `0x7ff7a1411483`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 24, line 64: `shr edx, 8`

*move green to the right*

```text
(gdb) x/i $rip
=> 0x7ff7a1411483 <main.main_Unpack+9>:    shr    edx,0x8
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a1411486     <main.main_Unpack+1…
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x207              [ CF PF IF ]
  rcx 0x7ff7a141300c     140701539053580        r10 0x5ffa7a           6290042                cs     0x33               51
* rdx 0x3dff             15871                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000003dff8b
0x5ffe70:    0x00000000007c71e0    0x00000000007c36f8
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `edx` 8 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0011 1101 1111 1111 1000 1011 before = 40631150000 0000 0000 0000 0011 1101 1111 1111 after = 15871`
- **Registers:**  `rdx` was `0x3dff8b` and is now `0x3dff`. `rip` was `0x7ff7a1411483` and is now `0x7ff7a1411486`. The instruction is 3 bytes long (`c1 ea 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 65: `and edx, 0xFF`

*keep only green*

```text
(gdb) x/i $rip
=> 0x7ff7a1411486 <main.main_Unpack+12>:    and    edx,0xff
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a141148c     <main.main_Unpack+1…
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff7a141300c     140701539053580        r10 0x5ffa7a           6290042                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000003dff8b
0x5ffe70:    0x00000000007c71e0    0x00000000007c36f8
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0011 1101 1111 1111 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 1111 1111 result = 255`
- **Registers:**  `rdx` was `0x3dff` and is now `0xff`. `rip` was `0x7ff7a1411486` and is now `0x7ff7a141148c`. The instruction is 6 bytes long (`81 e2 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 24, line 66: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7a141148c <main.main_Unpack+18>:    call   0x7ff7a1412600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a1411491     <main.main_Dark>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xd` and is now `0x9`. `rcx` was `0x7ff7a141300c` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `r10` was `0x5ffa7a` and is now `0x5ffa7e`. `rip` was `0x7ff7a141148c` and is now `0x7ff7a1411491`. The instruction is 5 bytes long (`e8 6f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 24, line 68: `lea rcx, [Text_Dark]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a1411491 <main.main_Dark>:    lea    rcx,[rip+0x1b80]        # 0x7ff7a1413018 <Text_Dark>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a1411498     <main.main_Dark+7>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7a1413018     140701539053592        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a1413018` goes into `rcx`. This is the address of `Text_Dark`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7a1413018`. `rip` was `0x7ff7a1411491` and is now `0x7ff7a1411498`. The instruction is 7 bytes long (`48 8d 0d 80 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 69: `mov edx, ebx`

*copy the color*

```text
(gdb) x/i $rip
=> 0x7ff7a1411498 <main.main_Dark+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a141149a     <main.main_Dark+9>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7a1413018     140701539053592        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x3dff8b           4063115                r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 4063115 (in hex `0x3dff8b`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3dff8b`. `rip` was `0x7ff7a1411498` and is now `0x7ff7a141149a`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 24, line 70: `shr edx, 1`

*halve everything*

```text
(gdb) x/i $rip
=> 0x7ff7a141149a <main.main_Dark+9>:    shr    edx,1
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a141149c     <main.main_Dark+11>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x207              [ CF PF IF ]
  rcx 0x7ff7a1413018     140701539053592        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x1effc5           2031557                r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It moves all bits of `edx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0011 1101 1111 1111 1000 1011 before = 40631150000 0000 0001 1110 1111 1111 1100 0101 after = 2031557`
- **Registers:**  `rdx` was `0x3dff8b` and is now `0x1effc5`. `rip` was `0x7ff7a141149a` and is now `0x7ff7a141149c`. The instruction is 2 bytes long (`d1 ea`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 24, line 71: `and edx, 0x7F7F7F`

*remove bits from the neighbor*

```text
(gdb) x/i $rip
=> 0x7ff7a141149c <main.main_Dark+11>:    and    edx,0x7f7f7f
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14114a2     <main.main_Dark+17>
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff7a1413018     140701539053592        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x1e7f45           1998661                r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0001 1110 1111 1111 1100 0101 first0000 0000 0111 1111 0111 1111 0111 1111 second0000 0000 0001 1110 0111 1111 0100 0101 result = 1998661`
- **Registers:**  `rdx` was `0x1effc5` and is now `0x1e7f45`. `rip` was `0x7ff7a141149c` and is now `0x7ff7a14114a2`. The instruction is 6 bytes long (`81 e2 7f 7f 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 24, line 72: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7a14114a2 <main.main_Dark+17>:    call   0x7ff7a1412600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14114a7     <main.main_Pop_Regi…
  rbx 0x3dff8b           4063115                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7a           6290042                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000001e7f45
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9` and is now `0xd`. `rcx` was `0x7ff7a1413018` and is now `0x5ffdb0`. `rdx` was `0x1e7f45` and is now `0x10000`. `r10` was `0x5ffa7e` and is now `0x5ffa7a`. `rip` was `0x7ff7a14114a2` and is now `0x7ff7a14114a7`. The instruction is 5 bytes long (`e8 59 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 24, line 74: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7a14114a7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14114a9     <main.main_Pop_Regi…
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7a           6290042                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000001e7f45
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x7ff7a14114a7` and is now `0x7ff7a14114a9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 24, line 75: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a14114a9 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14114ad     <main.main_Pop_Regi…
  rbx 0x3dff8b           4063115                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7a           6290042                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a1417040    0x00007ff7a14110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a14114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7a14114a9` and is now `0x7ff7a14114ad`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 24, line 76: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a14114ad <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14114ae     <main.main_Pop_Regi…
* rbx 0x7ff7a1417040     140701539070016        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7a           6290042                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a14110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a14114b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7a1417040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x3dff8b` and is now `0x7ff7a1417040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7a14114ad` and is now `0x7ff7a14114ae`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 41 a1 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 24, line 77: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7a14114ae <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a14110c9     <__tmainCRTStartup+…
  rbx 0x7ff7a1417040     140701539070016        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7a           6290042                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff7a1417048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a14114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/36xb 0x7ff7a1413000
0x7ff7a1413000 <__data_start__>:    0x63    0x6f    0x6c    0x6f    0x72    0x20    0x25    0x30
0x7ff7a1413008 <__data_start__+8>:    0x36    0x58    0x0a    0x00    0x67    0x72    0x65    0x65
0x7ff7a1413010 <Text_Green+4>:    0x6e    0x20    0x25    0x30    0x32    0x58    0x0a    0x00
0x7ff7a1413018 <Text_Dark>:    0x64    0x61    0x72    0x6b    0x20    0x20    0x25    0x30
0x7ff7a1413020 <Text_Dark+8>:    0x36    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a14110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7a14114ae` and is now `0x7ff7a14110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 41 a1 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [21-bits.pdf](../textbook/steps/21-bits.pdf) shows the steps of the other programs of this chapter, too: `broken` (3), `fixed` (3), `gaps` (4), `order` (4), `pack` (15), `passable` (6), `switches` (6), `trace` (8).

[Back to Week 29](WEEK029.md)
