# Week 79a: Every Line and Every Step in GDB

This is the second notebook of [Week 79](WEEK079.md), *The Map: From Above and Standing Up in 3D*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 78a](../WEEK078/WEEK078a.md) has stopped. There you also find the source code of `above`, and the way into `gdb`.

#### Step 98 of 127, line 95: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14b3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+53>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x9607870          157317232            * rip    0x7ff6f86e14b9     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744            * r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0x9781950          158865744              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9607870`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9607870` and is now `0xff5a5446`. `rip` was `0x7ff6f86e14b3` and is now `0x7ff6f86e14b9`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 127, line 96: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14b9 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+59>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0x9781978
0x9781978:    0x50    0x02    0xa9    0x0a    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x9607870          157317232            * rip    0x7ff6f86e14be     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0x9781950          158865744              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/8xb 0x9781978
0x9781978:    0x50    0x02    0xa9    0x0a    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds 158865744 (in hex `0x9781950`). It calculates `rbx+0x28` and gets `0x9781978`. `cmp` compares the memory at `[rbx+Line.back]`, which holds 178848336 (in hex `0xaa90250`), with the number `0`. Secretly it subtracts: 178848336 − 0 = 178848336. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6f86e14b9` and is now `0x7ff6f86e14be`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x9781978`: `50 02 a9 0a 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 178848336 (in hex `0xaa90250`).

#### Step 100 of 127, line 97: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14be <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x9607870          157317232            * rip    0x7ff6f86e14c2     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0x9781950          158865744              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040      * r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is yes, so it copies `0xff5a5446` (with a sign that is -10857402) from `r9d` into `r11d`.
- **Registers:**  `r11` was `0xff88ff39` and is now `0xff5a5446`. `rip` was `0x7ff6f86e14be` and is now `0x7ff6f86e14c2`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 127, line 98: `mov ecx, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14c2 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+68>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x9607870          157317232            * rip    0x7ff6f86e14c5     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
* rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 107 (in hex `0x6b`). Before, `ecx` held `0x9781950`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x9781950` and is now `0x6b`. `rip` was `0x7ff6f86e14c2` and is now `0x7ff6f86e14c5`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 127, line 99: `mov edx, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14c5 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+71>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x9607870          157317232            * rip    0x7ff6f86e14c8     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
* rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 335 (in hex `0x14f`). Before, `edx` held `0xf8a6b048`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ff6f8a6b048` and is now `0x14f`. `rip` was `0x7ff6f86e14c5` and is now `0x7ff6f86e14c8`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 127, line 100: `mov r8d, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14c8 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+74>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                  * r8  0x6b               107                  * rip    0x7ff6f86e14cb     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 107 (in hex `0x6b`). Before, `r8d` held `0x9607870`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9607870` and is now `0x6b`. `rip` was `0x7ff6f86e14c8` and is now `0x7ff6f86e14cb`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 127, line 101: `mov r9d, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14cb <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+77>:    mov    r9d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x6b               107                  * rip    0x7ff6f86e14ce     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744            * r9  0x122              290                    eflags 0x206              [ PF IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r9d`. The number is 290 (in hex `0x122`). Before, `r9d` held `0xff5a5446`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0xff5a5446` and is now `0x122`. `rip` was `0x7ff6f86e14cb` and is now `0x7ff6f86e14ce`. The instruction is 3 bytes long (`45 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 127, line 102: `mov [rsp+32], r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14ce <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+80>:    mov    DWORD PTR [rsp+0x20],r11d
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x6b               107                  * rip    0x7ff6f86e14d3     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0x122              290                    eflags 0x206              [ PF IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff5a5446    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x46    0x54    0x5a    0xff
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rsp` holds 6290880 (in hex `0x5ffdc0`). It calculates `rsp+0x20` and gets `0x5ffde0`. It copies 4 bytes from `r11d` into the memory at `[rsp+32]`. The number is `0xff5a5446` (with a sign that is -10857402). Before, the memory at `[rsp+32]` held `0xff88ff39`. That old number is gone now. `r11d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6f86e14ce` and is now `0x7ff6f86e14d3`. The instruction is 5 bytes long (`44 89 5c 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffde0` were `39 ff 88 ff` and are now `46 54 5a ff`. The lowest byte stands first. As a number that is `0xff5a5446` (with a sign that is -10857402).

#### Step 106 of 127, line 103: `call DrawLine`

*draw the line*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14d3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+85>:    call   0x7ff6f8797960 <DrawLine>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6f8a6b048     140698710356040      * r8  0x9607870          157317232            * rip    0x7ff6f86e14d8     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744            * r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x968e000          157868032              cs     0x33               51
* rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff5a5446    0x00007ffc11f92f5b
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43910000, 0x0, 0x0, 0x0}, v2_double = {0x43910000, 0x0}, v16_int8 = {0x0, 0x0, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43910000, 0x0, 0x0, 0x0}, v2_int64 = {0x43910000, 0x0}, uint128 = 0x43910000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
```

- **What:** It calls a function that we did not write: `DrawLine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6b` and is now `0x7ff6f8a6b048`. `rcx` was `0x6b` and is now `0xff`. `rdx` was `0x14f` and is now `0x7ff6f8a6b048`. `r8` was `0x6b` and is now `0x9607870`. `r9` was `0x122` and is now `0x9607870`. `r10` was `0x122` and is now `0x968e000`. `rip` was `0x7ff6f86e14d3` and is now `0x7ff6f86e14d8`. The instruction is 5 bytes long (`e8 88 64 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 127, line 105: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14d8 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14dc     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00000000000e8d10    0x000000000000004a
0x5ffe00:    0x0000000009781950    0x00007ff6f86e14ff
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290880 (in hex `0x5ffdc0`). The processor calculates 6290880 + 48 = 6290928 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdf0`. `rip` was `0x7ff6f86e14d8` and is now `0x7ff6f86e14dc`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 108 of 127, line 106: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14dc <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14de     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2e               46                   * r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x000000000000004a    0x0000000009781950
0x5ffe08:    0x00007ff6f86e14ff    0x000000000000002e
0x5ffe18:    0x00007ff6f86e3846    0x0000000000004100
0x5ffe28:    0x00007ff6f8a73490    0x00000000000e8d10
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 953616 (in hex `0xe8d10`). Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `r13` was `0x14f` and is now `0xe8d10`. `rip` was `0x7ff6f86e14dc` and is now `0x7ff6f86e14de`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `10 8d 0e 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 127, line 107: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14de <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14e0     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                    * r12 0x4a               74                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000009781950    0x00007ff6f86e14ff
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
0x5ffe30:    0x00000000000e8d10    0x0000000000000001
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 74 (in hex `0x4a`). Then `rsp` becomes 8 larger: `0x5ffdf8` becomes `0x5ffe00`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `r12` was `0x6b` and is now `0x4a`. `rip` was `0x7ff6f86e14de` and is now `0x7ff6f86e14e0`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `4a 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 110 of 127, line 108: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14e0 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14e1     <Draw_Flat_Line.Dra…
  rbx 0x9781950          158865744              r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff6f86e14ff    0x000000000000002e
0x5ffe18:    0x00007ff6f86e3846    0x0000000000004100
0x5ffe28:    0x00007ff6f8a73490    0x00000000000e8d10
0x5ffe38:    0x0000000000000001    0x00007ff6f8a73490
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 158865744 (in hex `0x9781950`). Then `rsp` becomes 8 larger: `0x5ffe00` becomes `0x5ffe08`.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe08`. `rip` was `0x7ff6f86e14e0` and is now `0x7ff6f86e14e1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe00`. There stood `50 19 78 09 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 127, line 109: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14e1 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14ff     <Draw_All_Lines.Dra…
  rbx 0x9781950          158865744              r9  0x9607870          157317232              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
0x5ffe30:    0x00000000000e8d10    0x0000000000000001
0x5ffe40:    0x00007ff6f8a73490    0x00007ff6f86e1546
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f86e14ff`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe10`. `rip` was `0x7ff6f86e14e1` and is now `0x7ff6f86e14ff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `ff 14 6e f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 112 of 127, line 129: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff6f86e14ff <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e1503     <Draw_All_Lines.Dra…
* rbx 0x9781980          158865792              r9  0x9607870          157317232            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
0x5ffe30:    0x00000000000e8d10    0x0000000000000001
0x5ffe40:    0x00007ff6f8a73490    0x00007ff6f86e1546
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held 158865744 (in hex `0x9781950`). The processor calculates 158865744 + 48 = 158865792 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x9781950` and is now `0x9781980`. `rip` was `0x7ff6f86e14ff` and is now `0x7ff6f86e1503`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 127, line 130: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1503 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e1506     <Draw_All_Lines.Dra…
  rbx 0x9781980          158865792              r9  0x9607870          157317232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                    * r12 0x49               73                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
0x5ffe30:    0x00000000000e8d10    0x0000000000000001
0x5ffe40:    0x00007ff6f8a73490    0x00007ff6f86e1546
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 74 (in hex `0x4a`). `dec` subtracts 1, and now it holds 73 (in hex `0x49`).
- **Registers:**  `r12` was `0x4a` and is now `0x49`. `rip` was `0x7ff6f86e1503` and is now `0x7ff6f86e1506`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 127, line 131: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1506 <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x7ff6f86e14f7 <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e14f7     <Draw_All_Lines.Dra…
  rbx 0x9781980          158865792              r9  0x9607870          157317232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x49               73                     ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6f86e3846
0x5ffe20:    0x0000000000004100    0x00007ff6f8a73490
0x5ffe30:    0x00000000000e8d10    0x0000000000000001
0x5ffe40:    0x00007ff6f8a73490    0x00007ff6f86e1546
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6f86e1506` and is now `0x7ff6f86e14f7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-8
(gdb) continue
```

#### Step 115 of 127, line 133: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1508 <Draw_All_Lines.Draw_All_Lines_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e150c     <Draw_All_Lines.Dra…
  rbx 0x9782730          158869296              r9  0x9607870          157317232            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff6f8a73490
0x5ffe48:    0x00007ff6f86e1546    0x00007ff6f8a73490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 40 = 6291000 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe38`. `rip` was `0x7ff6f86e1508` and is now `0x7ff6f86e150c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 116 of 127, line 134: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e150c <Draw_All_Lines.Draw_All_Lines_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e150e     <Draw_All_Lines.Dra…
  rbx 0x9782730          158869296              r9  0x9607870          157317232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff6f8a73490    0x00007ff6f86e1546
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe38` becomes `0x5ffe40`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6f86e150c` and is now `0x7ff6f86e150e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 117 of 127, line 135: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e150e <Draw_All_Lines.Draw_All_Lines_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e150f     <Draw_All_Lines.Dra…
* rbx 0x7ff6f8a73490     140698710389904        r9  0x9607870          157317232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6f86e1546    0x00007ff6f8a73490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6f8a73490    0x0000000000000001
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6f8a73490`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0x9782730` and is now `0x7ff6f8a73490`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff6f86e150e` and is now `0x7ff6f86e150f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `90 34 a7 f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 118 of 127, line 136: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6f86e150f <Draw_All_Lines.Draw_All_Lines_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f8a6b048     140698710356040        r8  0x9607870          157317232            * rip    0x7ff6f86e1546     <main.main_Next+14>
  rbx 0x7ff6f8a73490     140698710389904        r9  0x9607870          157317232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x968e000          157868032              cs     0x33               51
  rdx 0x7ff6f8a6b048     140698710356040        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f86e1546`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6f86e150f` and is now `0x7ff6f86e1546`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `46 15 6e f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 119 of 127, line 160: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1546 <main.main_Next+14>:    call   0x7ff6f86e3854 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6f86e154b     <main.main_Next+19>
  rbx 0x7ff6f8a73490     140698710389904      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x11cf00           1167104              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x29c800           2738176                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6f8a6b048` and is now `0x1`. `rcx` was `0xff` and is now `0x11cf00`. `rdx` was `0x7ff6f8a6b048` and is now `0x0`. `r8` was `0x9607870` and is now `0x0`. `r9` was `0x9607870` and is now `0x0`. `r10` was `0x968e000` and is now `0xc1f0`. `r11` was `0xff88ff39` and is now `0x29c800`. `rip` was `0x7ff6f86e1546` and is now `0x7ff6f86e154b`. The instruction is 5 bytes long (`e8 09 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 127, line 161: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6f86e154b <main.main_Next+19>:    jmp    0x7ff6f86e1538 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6f86e1538     <main.main_Next>
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x11cf00           1167104                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x29c800           2738176                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6f86e154b` and is now `0x7ff6f86e1538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 127, line 156: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6f86e1538 <main.main_Next>:    call   0x7ff6f86e3815 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f86e153d     <main.main_Next+5>
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x11cf00           1167104              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x29c800           2738176                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff6f86e1538` and is now `0x7ff6f86e153d`. The instruction is 5 bytes long (`e8 d8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 122 of 127, line 157: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6f86e153d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f86e153f     <main.main_Next+7>
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x11cf00           1167104                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x29c800           2738176                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6f86e153d` and is now `0x7ff6f86e153f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 127, line 158: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6f86e153f <main.main_Next+7>:    je     0x7ff6f86e154d <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f86e154d     <main.main_Close>
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x11cf00           1167104                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x29c800           2738176                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6f86e153f` and is now `0x7ff6f86e154d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 127, line 163: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6f86e154d <main.main_Close>:    call   0x7ff6f86e3862 <Close_Screen>
(gdb) nexti
[Thread 4752.0x22b0 exited with code 0]
[Thread 4752.0x1bfc exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f86e1552     <main.main_Pop_Regi…
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6f8814aa3     140698707905187        cs     0x33               51
* rdx 0x7ff6f8814aa3     140698707905187      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x11cf00` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6f8814aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff6f8814aa3`. `r11` was `0x29c800` and is now `0x246`. `rip` was `0x7ff6f86e154d` and is now `0x7ff6f86e1552`. The instruction is 5 bytes long (`e8 10 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 125 of 127, line 165: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1552 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f86e1554     <main.main_Pop_Regi…
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6f8814aa3     140698707905187        cs     0x33               51
  rdx 0x7ff6f8814aa3     140698707905187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f8a73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f8a73490
0x5ffe80:    0x0000000000000001    0x00007ff6f86e10c9
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6f86e1552` and is now `0x7ff6f86e1554`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 127, line 166: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1554 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f86e1558     <main.main_Pop_Regi…
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6f8814aa3     140698707905187        cs     0x33               51
  rdx 0x7ff6f8814aa3     140698707905187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f86e10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f87f8180    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6f86e1554` and is now `0x7ff6f86e1558`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 127 of 127, line 167: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6f86e1558 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f86e10c9     <__tmainCRTStartup+…
  rbx 0x7ff6f8a73490     140698710389904        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6f8814aa3     140698707905187        cs     0x33               51
  rdx 0x7ff6f8814aa3     140698707905187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d10            953616                 es     0x2b               43
  rbp 0x7ff6f8a73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0xe88a0            952480                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f87f8180
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/39xb 0x7ff6f87fb000
0x7ff6f87fb000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff6f87fb008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff6f87fb010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff6f87fb018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff6f87fb020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f86e10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6f86e1558` and is now `0x7ff6f86e10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 6e f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `things.asm`: the source code

```nasm
;
; FILE: things.asm
;
; DESCRIPTION:
; Solution: the map with all its things.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_List                                               ; all things that the map asks for
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Map", 0                                            ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Left_Edge:
  dd        40.0                                                ; pixels free on the left
Lower_Edge:
  dd        380.0                                               ; here Y is 0
Small:
  dd        0.35                                                ; pixels for one unit of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds a place of the map on the screen.
;
; @details North is up, as in the editor.
;
; @param   xmm0  X on the map
; @param   xmm1  Y on the map
; @retval  eax  X on the screen, r10d Y on the screen
;
Flat_Place:
.Flat_Place_Start:
  mulss     xmm0, [Small]                                       ; make it smaller
  addss     xmm0, [Left_Edge]                                   ; leave some room
  cvtss2si  eax, xmm0                                           ; X as a whole number
  mulss     xmm1, [Small]                                       ; make it smaller
  movss     xmm0, [Lower_Edge]                                  ; load the lower edge
  subss     xmm0, xmm1                                          ; the screen counts down
  cvtss2si  r10d, xmm0                                          ; Y as a whole number
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map from above.
;
; @details A line with only one side is a wall.
;
; @param   rcx  address of the line
; @retval  None
;
Draw_Flat_Line:
.Draw_Flat_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  call      Flat_Place                                          ; where is it on the screen?
  mov       r12d, eax                                           ; keep X
  mov       r13d, r10d                                          ; keep Y
  movss     xmm0, [rbx+Line.x2]                                 ; load X of the end
  movss     xmm1, [rbx+Line.y2]                                 ; load Y of the end
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, GREEN                                         ; expect a wall
  mov       r9d, GRAY                                           ; color of an open line
  cmp       qword [rbx+Line.back], 0                            ; is there a room behind it?
  cmovne    r11d, r9d                                           ; if so, one can look through
  mov       ecx, r12d                                           ; load X of the start
  mov       edx, r13d                                           ; load Y of the start
  mov       r8d, eax                                            ; load X of the end
  mov       r9d, r10d                                           ; load Y of the end
  mov       [rsp+32], r11d                                      ; the color is place 5
  call      DrawLine                                            ; draw the line
.Draw_Flat_Line_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws every line of the map.
;
; @details The list knows where they are and how many.
;
; @param   None
; @retval  None
;
Draw_All_Lines:
.Draw_All_Lines_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_All_Lines_Next:
  mov       rcx, rbx                                            ; load the line
  call      Draw_Flat_Line                                      ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws a point for each thing.
;
; @details The start of the player is green, enemies are red.
;
; @param   None
; @retval  None
;
Draw_All_Places:
.Draw_All_Places_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rbx, [Place_List+List.items]                        ; begin with the first thing
  mov       r12d, [Place_List+List.count]                       ; load the number of things
.Draw_All_Places_Next:
  movss     xmm0, [rbx+Place.x]                                 ; load X
  movss     xmm1, [rbx+Place.y]                                 ; load Y
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, WHITE                                         ; expect an item
  mov       r9d, GREEN                                          ; color of the player
  cmp       dword [rbx+Place.type], 1                           ; is it the start of the player?
  cmove     r11d, r9d                                           ; if so, it is green
  mov       r9d, RED                                            ; color of the enemies
  cmp       dword [rbx+Place.type], 3004                        ; is it a soldier?
  cmove     r11d, r9d                                           ; if so, it is red
  cmp       dword [rbx+Place.type], 3001                        ; is it an imp?
  cmove     r11d, r9d                                           ; if so, it is red
  lea       ecx, [rax-3]                                        ; its left edge
  lea       edx, [r10-3]                                        ; its top edge
  mov       r8d, 6                                              ; load the width
  mov       r9d, 6                                              ; load the height
  mov       [rsp+32], r11d                                      ; the color is place 5
  call      DrawRectangle                                       ; draw the point
  add       rbx, Place_size                                     ; go to the next thing
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Places_Next                               ; repeat for all
.Draw_All_Places_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the map and what stands on it.
;
; @details The type of a thing is a number that the editor knows, too.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
  call      Draw_All_Places                                     ; draw all things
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

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`             | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                    | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`               | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawLine`                   | `DrawLine` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`              | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern Line_List`                  | `Line_List` is not in this file. The linker finds it in a library. |
| 21       | `extern Load_Map`                   | `Load_Map` is not in this file. The linker finds it in another file. |
| 22       | `extern Next_Picture`               | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`                | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Place_List`                 | `Place_List` is not in this file. The linker finds it in a library. |
| 25       | `extern Show_Picture`               | `Show_Picture` is not in this file. The linker finds it in another file. |
| 27       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 33       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Title:`                            | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 35       | `db "Map", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `File_Map:`                         | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 37       | `db "../wads/book.wad", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Name_Of_Map:`                      | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 39       | `db "MAP01", 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `Left_Edge:`                        | A name for the memory that follows. In the code, `Left_Edge` is the address of its first byte, and `[Left_Edge]` is what lies there. |
| 41       | `dd 40.0`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `Lower_Edge:`                       | A name for the memory that follows. In the code, `Lower_Edge` is the address of its first byte, and `[Lower_Edge]` is what lies there. |
| 43       | `dd 380.0`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 44       | `Small:`                            | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 45       | `dd 0.35`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 51       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 62       | `Flat_Place:`                       | The function `Flat_Place` begins here. What it does: Finds a place of the map on the screen. |
| 63       | `.Flat_Place_Start:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Flat_Place_Start`. |
| 64       | `mulss xmm0, [Small]`               | It multiplies `xmm0` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm0`. No flag changes. |
| 65       | `addss xmm0, [Left_Edge]`           | It adds the number in memory at the place that is called `Left_Edge` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `cvtss2si eax, xmm0`                | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 67       | `mulss xmm1, [Small]`               | It multiplies `xmm1` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm1`. No flag changes. |
| 68       | `movss xmm0, [Lower_Edge]`          | It reads a float (4 bytes) from the memory at the place that is called `Lower_Edge` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 69       | `subss xmm0, xmm1`                  | It subtracts the number in `xmm1` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 70       | `cvtss2si r10d, xmm0`               | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `r10d`. No flag changes. |
| 71       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `Draw_Flat_Line:`                   | The function `Draw_Flat_Line` begins here. What it does: Draws one line of the map from above. |
| 82       | `.Draw_Flat_Line_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Push_Registers`. |
| 83       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 85       | `push r13`                          | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `sub rsp, 48`                       | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 87       | `mov rbx, rcx`                      | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 88       | `movss xmm0, [rbx+Line.x1]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x1` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 89       | `movss xmm1, [rbx+Line.y1]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y1` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 90       | `call Flat_Place`                   | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 91       | `mov r12d, eax`                     | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 92       | `mov r13d, r10d`                    | It copies the number in `r10d` into `r13d`. `r10d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 93       | `movss xmm0, [rbx+Line.x2]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x2` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 94       | `movss xmm1, [rbx+Line.y2]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y2` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 95       | `call Flat_Place`                   | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 96       | `mov r11d, GREEN`                   | It puts the number `GREEN` (that is 0xFF88FF39) into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 97       | `mov r9d, GRAY`                     | It puts the number `GRAY` (that is 0xFF5A5446) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 98       | `cmp qword [rbx+Line.back], 0`      | It compares the number in memory at the address in `rbx` plus the distance of the field `Line.back` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 99       | `cmovne r11d, r9d`                  | It copies the number in `r9d` into `r11d`, but only if the two numbers were different (ZF is 0). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 100      | `mov ecx, r12d`                     | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 101      | `mov edx, r13d`                     | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 102      | `mov r8d, eax`                      | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 103      | `mov r9d, r10d`                     | It copies the number in `r10d` into `r9d`. `r10d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 104      | `mov [rsp+32], r11d`                | It copies the number in `r11d` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 105      | `call DrawLine`                     | It calls the function `DrawLine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawLine`. When `DrawLine` is done, its `ret` comes back to the next line. What `DrawLine` does: draws a line. |
| 106      | `.Draw_Flat_Line_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Pop_Registers`. |
| 107      | `add rsp, 48`                       | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 108      | `pop r13`                           | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 121      | `Draw_All_Lines:`                   | The function `Draw_All_Lines` begins here. What it does: Draws every line of the map. |
| 122      | `.Draw_All_Lines_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Push_Registers`. |
| 123      | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 124      | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 125      | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 126      | `mov rbx, [Line_List+List.items]`   | It goes to the memory at the address of `Line_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 127      | `mov r12d, [Line_List+List.count]`  | It goes to the memory at the address of `Line_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 128      | `.Draw_All_Lines_Next:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Next`. |
| 129      | `mov rcx, rbx`                      | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 130      | `call Draw_Flat_Line`               | It calls the function `Draw_Flat_Line`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Flat_Line`. When `Draw_Flat_Line` is done, its `ret` comes back to the next line. What `Draw_Flat_Line` does: Draws one line of the map from above. |
| 131      | `add rbx, Line_size`                | It adds the number `Line_size` (the bytes of one whole `Line`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 132      | `dec r12d`                          | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 133      | `jnz .Draw_All_Lines_Next`          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_All_Lines_Next`. If no, it simply goes on with the next line. |
| 134      | `.Draw_All_Lines_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Pop_Registers`. |
| 135      | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 136      | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 137      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 138      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 148      | `Draw_All_Places:`                  | The function `Draw_All_Places` begins here. What it does: Draws a point for each thing. |
| 149      | `.Draw_All_Places_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Push_Registers`. |
| 150      | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 151      | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 152      | `sub rsp, 56`                       | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 153      | `mov rbx, [Place_List+List.items]`  | It goes to the memory at the address of `Place_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 154      | `mov r12d, [Place_List+List.count]` | It goes to the memory at the address of `Place_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 155      | `.Draw_All_Places_Next:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Next`. |
| 156      | `movss xmm0, [rbx+Place.x]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Place.x` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 157      | `movss xmm1, [rbx+Place.y]`         | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Place.y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 158      | `call Flat_Place`                   | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 159      | `mov r11d, WHITE`                   | It puts the number `WHITE` (that is 0xFFEEF0EB) into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 160      | `mov r9d, GREEN`                    | It puts the number `GREEN` (that is 0xFF88FF39) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 161      | `cmp dword [rbx+Place.type], 1`     | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 162      | `cmove r11d, r9d`                   | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 163      | `mov r9d, RED`                      | It puts the number `RED` (that is 0xFF3C28E6) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 164      | `cmp dword [rbx+Place.type], 3004`  | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 3004. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 165      | `cmove r11d, r9d`                   | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 166      | `cmp dword [rbx+Place.type], 3001`  | It compares the number in memory at the address in `rbx` plus the distance of the field `Place.type` (4 bytes) with the number 3001. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 167      | `cmove r11d, r9d`                   | It copies the number in `r9d` into `r11d`, but only if both numbers were equal (ZF is 1). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 168      | `lea ecx, [rax-3]`                  | It works out the address in `rax` minus 3 and puts this address into `ecx`. It only calculates: it does not read the memory. No flag changes. |
| 169      | `lea edx, [r10-3]`                  | It works out the address in `r10` minus 3 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 170      | `mov r8d, 6`                        | It puts the number 6 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 171      | `mov r9d, 6`                        | It puts the number 6 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 172      | `mov [rsp+32], r11d`                | It copies the number in `r11d` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 173      | `call DrawRectangle`                | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 174      | `add rbx, Place_size`               | It adds the number `Place_size` (the bytes of one whole `Place`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 175      | `dec r12d`                          | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 176      | `jnz .Draw_All_Places_Next`         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_All_Places_Next`. If no, it simply goes on with the next line. |
| 177      | `.Draw_All_Places_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Places_Pop_Registers`. |
| 178      | `add rsp, 56`                       | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 179      | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 180      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 181      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 191      | `main:`                             | The function `main` begins here. What it does: Shows the map and what stands on it. |
| 192      | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 193      | `sub rsp, 56`                       | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 194      | `lea rcx, [Title]`                  | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 195      | `call Open_Screen`                  | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 196      | `lea rcx, [File_Map]`               | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 197      | `call Add_Wad`                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 198      | `lea rcx, [Name_Of_Map]`            | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 199      | `call Load_Map`                     | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 200      | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 201      | `call Next_Picture`                 | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 202      | `test eax, eax`                     | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 203      | `jz .main_Close`                    | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 204      | `call Draw_All_Lines`               | It calls the function `Draw_All_Lines`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_All_Lines`. When `Draw_All_Lines` is done, its `ret` comes back to the next line. What `Draw_All_Lines` does: Draws every line of the map. |
| 205      | `call Draw_All_Places`              | It calls the function `Draw_All_Places`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_All_Places`. When `Draw_All_Places` is done, its `ret` comes back to the next line. What `Draw_All_Places` does: Draws a point for each thing. |
| 206      | `call Show_Picture`                 | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 207      | `jmp .main_Next`                    | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 208      | `.main_Close:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 209      | `call Close_Screen`                 | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 210      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 211      | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 212      | `add rsp, 56`                       | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 213      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `things` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK079
PS> ..\engine\build.ps1 things
Built: things.exe
PS> gdb -q .\things.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a0151591 in main ()
(gdb) x/i $rip
=> 0x7ff7a0151591 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 79 things
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 161, line 193: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151591 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04e35d0     140701523129808        r8  0x67fc70           6814832              * rip    0x7ff7a0151595     <main+4>
  rbx 0x7ff7a04e3490     140701523129488        r9  0x679f98           6791064                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5cd28a217a00     102059330337280        cs     0x33               51
  rdx 0x678e40           6786624                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff7a0151591` and is now `0x7ff7a0151595`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 161, line 194: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7a0151595 <main+4>:    lea    rcx,[rip+0x119a64]        # 0x7ff7a026b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04e35d0     140701523129808        r8  0x67fc70           6814832              * rip    0x7ff7a015159c     <main+11>
  rbx 0x7ff7a04e3490     140701523129488        r9  0x679f98           6791064                eflags 0x206              [ PF IF ]
* rcx 0x7ff7a026b000     140701520539648        r10 0x5cd28a217a00     102059330337280        cs     0x33               51
  rdx 0x678e40           6786624                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a026b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7a026b000`. `rip` was `0x7ff7a0151595` and is now `0x7ff7a015159c`. The instruction is 7 bytes long (`48 8d 0d 64 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 161, line 195: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7a015159c <main+11>:    call   0x7ff7a0153870 <Open_Screen>
(gdb) nexti
[New Thread 11076.0x430c]
[New Thread 11076.0x5b40]
[New Thread 11076.0x58ac]
[New Thread 11076.0x3640]
[Thread 11076.0x3640 exited with code 0]
[New Thread 11076.0x4958]
[New Thread 11076.0x6824]
[New Thread 11076.0x2308]
[New Thread 11076.0x51ac]
[Thread 11076.0x51ac exited with code 0]
[Thread 11076.0x4958 exited with code 1]
[New Thread 11076.0x22e4]
[New Thread 11076.0x6ab8]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7a01515a1     <main+16>
  rbx 0x7ff7a04e3490     140701523129488      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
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

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a04e35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7a026b000` and is now `0x3c`. `rdx` was `0x678e40` and is now `0x71c18690`. `r8` was `0x67fc70` and is now `0xe3830d20`. `r9` was `0x679f98` and is now `0xbeeb8da01859f727`. `r10` was `0x5cd28a217a00` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7a015159c` and is now `0x7ff7a01515a1`. The instruction is 5 bytes long (`e8 cf 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 161, line 196: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7a01515a1 <main+16>:    lea    rcx,[rip+0x119a5c]        # 0x7ff7a026b004 <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7a01515a8     <main+23>
  rbx 0x7ff7a04e3490     140701523129488        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff7a026b004     140701520539652        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a026b004` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff7a026b004`. `rip` was `0x7ff7a01515a1` and is now `0x7ff7a01515a8`. The instruction is 7 bytes long (`48 8d 0d 5c 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 161, line 197: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff7a01515a8 <main+23>:    call   0x7ff7a0154b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515ad     <main+28>
  rbx 0x7ff7a04e3490     140701523129488      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x95b1128          156963112            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff7a026b004` and is now `0x95b1128`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x5000000000000000`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7a01515a8` and is now `0x7ff7a01515ad`. The instruction is 5 bytes long (`e8 7f 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 161, line 198: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff7a01515ad <main+28>:    lea    rcx,[rip+0x119a61]        # 0x7ff7a026b015 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515b4     <main+35>
  rbx 0x7ff7a04e3490     140701523129488        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7a026b015     140701520539669        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a026b015` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x95b1128` and is now `0x7ff7a026b015`. `rip` was `0x7ff7a01515ad` and is now `0x7ff7a01515b4`. The instruction is 7 bytes long (`48 8d 0d 61 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 161, line 199: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff7a01515b4 <main+35>:    call   0x7ff7a015304b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515b9     <main.main_Next>
  rbx 0x7ff7a04e3490     140701523129488      * r9  0x670070           6750320              * eflags 0x202              [ IF ]
* rcx 0x95af364          156955492            * r10 0x1                1                      cs     0x33               51
* rdx 0x95b12f0          156963568            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7a026b015` and is now `0x95af364`. `rdx` was `0x10000` and is now `0x95b12f0`. `r9` was `0x0` and is now `0x670070`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff7a01515b4` and is now `0x7ff7a01515b9`. The instruction is 5 bytes long (`e8 92 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 161, line 201: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7a01515b9 <main.main_Next>:    call   0x7ff7a0153895 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515be     <main.main_Next+5>
  rbx 0x7ff7a04e3490     140701523129488      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x95af364` and is now `0x5ffdc0`. `rdx` was `0x95b12f0` and is now `0x0`. `r9` was `0x670070` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x246`. `rip` was `0x7ff7a01515b9` and is now `0x7ff7a01515be`. The instruction is 5 bytes long (`e8 d7 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 161, line 202: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7a01515be <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515c0     <main.main_Next+7>
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7a01515be` and is now `0x7ff7a01515c0`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 161, line 203: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7a01515c0 <main.main_Next+7>:    je     0x7ff7a01515d3 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01515c2     <main.main_Next+9>
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
0x5ffe80:    0x0000000000000001    0x00007ff7a01510c9
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7a01515c0` and is now `0x7ff7a01515c2`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 161, line 204: `call Draw_All_Lines`

*draw all lines*

```text
(gdb) x/i $rip
=> 0x7ff7a01515c2 <main.main_Next+9>:    call   0x7ff7a01514e2 <Draw_All_Lines.Draw_All_Lines_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514e2     <Draw_All_Lines.Dra…
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a01515c7    0x00007ff7a04e3490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7a04e3490    0x0000000000000001
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a01515c7`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_All_Lines`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7a01515c2` and is now `0x7ff7a01514e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c7 15 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a01515c7`.

#### Step 12 of 161, line 123: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e2 <Draw_All_Lines.Draw_All_Lines_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514e3     <Draw_All_Lines.Dra…
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
0x5ffe50:    0x00007ff7a04e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff7a04e3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7a01514e2` and is now `0x7ff7a01514e3`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `90 34 4e a0 f7 7f 00 00`. As a number that is `0x7ff7a04e3490`.

#### Step 13 of 161, line 124: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e3 <Draw_All_Lines.Draw_All_Lines_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514e5     <Draw_All_Lines.Dra…
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
0x5ffe48:    0x00007ff7a01515c7    0x00007ff7a04e3490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7a01514e3` and is now `0x7ff7a01514e5`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 14 of 161, line 125: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e5 <Draw_All_Lines.Draw_All_Lines_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514e9     <Draw_All_Lines.Dra…
  rbx 0x7ff7a04e3490     140701523129488        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 40 = 6290960 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe10`. `rip` was `0x7ff7a01514e5` and is now `0x7ff7a01514e9`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 161, line 126: `mov rbx, [Line_List+List.items]`

*begin with the first line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e9 <Draw_All_Lines.Draw_All_Lines_Push_Registers+7>:    mov    rbx,QWORD PTR [rip+0x11ce18]        # 0x7ff7a026e308 <Line_List+16>
(gdb) x/8xb 0x7ff7a026e308
0x7ff7a026e308 <Line_List+16>:    0x10    0x94    0x9a    0x0a    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514f0     <Draw_All_Lines.Dra…
* rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/8xb 0x7ff7a026e308
0x7ff7a026e308 <Line_List+16>:    0x10    0x94    0x9a    0x0a    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026e308`. It copies 8 bytes from the memory at `[Line_List+List.items]` into `rbx`. The number is 177902608 (in hex `0xa9a9410`). Before, `rbx` held `0x7ff7a04e3490`. That old number is gone now. The memory at `[Line_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7a04e3490` and is now `0xa9a9410`. `rip` was `0x7ff7a01514e9` and is now `0x7ff7a01514f0`. The instruction is 7 bytes long (`48 8b 1d 18 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026e308`: `10 94 9a 0a 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 177902608 (in hex `0xa9a9410`).

#### Step 16 of 161, line 127: `mov r12d, [Line_List+List.count]`

*load the number of lines*

```text
(gdb) x/i $rip
=> 0x7ff7a01514f0 <Draw_All_Lines.Draw_All_Lines_Push_Registers+14>:    mov    r12d,DWORD PTR [rip+0x11ce19]        # 0x7ff7a026e310 <Line_List+24>
(gdb) x/4xb 0x7ff7a026e310
0x7ff7a026e310 <Line_List+24>:    0x4b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514f7     <Draw_All_Lines.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/4xb 0x7ff7a026e310
0x7ff7a026e310 <Line_List+24>:    0x4b    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026e310`. It copies 4 bytes from the memory at `[Line_List+List.count]` into `r12d`. The number is 75 (in hex `0x4b`). Before, `r12d` held `1`. That old number is gone now. The memory at `[Line_List+List.count]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x4b`. `rip` was `0x7ff7a01514f0` and is now `0x7ff7a01514f7`. The instruction is 7 bytes long (`44 8b 25 19 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026e310`: `4b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 75 (in hex `0x4b`).

#### Step 17 of 161, line 129: `mov rcx, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514f7 <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514fa     <Draw_All_Lines.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 177902608 (in hex `0xa9a9410`). Before, `rcx` held `0x5ffdc0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0xa9a9410`. `rip` was `0x7ff7a01514f7` and is now `0x7ff7a01514fa`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 161, line 130: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff7a01514fa <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x7ff7a015147e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015147e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a01514ff`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe08`. `rip` was `0x7ff7a01514fa` and is now `0x7ff7a015147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe08`, holds `ff 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a01514ff`.

#### Step 19 of 161, line 83: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a015147e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015147f     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x000000000a9a9410    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe08` becomes `0x5ffe00`. Then the number 177902608 (in hex `0xa9a9410`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe00`. `rip` was `0x7ff7a015147e` and is now `0x7ff7a015147f`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe00`, holds `10 94 9a 0a 00 00 00 00`. As a number that is 177902608 (in hex `0xa9a9410`).

#### Step 20 of 161, line 84: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a015147f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151481     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x000000000000004b    0x000000000a9a9410
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe00` becomes `0x5ffdf8`. Then the number 75 (in hex `0x4b`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff7a015147f` and is now `0x7ff7a0151481`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `4b 00 00 00 00 00 00 00`. As a number that is 75 (in hex `0x4b`).

#### Step 21 of 161, line 85: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151481 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151483     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
0x5ffe00:    0x000000000a9a9410    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number 6786624 (in hex `0x678e40`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff7a0151481` and is now `0x7ff7a0151483`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `40 8e 67 00 00 00 00 00`. As a number that is 6786624 (in hex `0x678e40`).

#### Step 22 of 161, line 86: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151483 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151487     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 48 = 6290880 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdc0`. `rip` was `0x7ff7a0151483` and is now `0x7ff7a0151487`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 161, line 87: `mov rbx, rcx`

*keep the line*

```text
(gdb) x/i $rip
=> 0x7ff7a0151487 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015148a     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 177902608 (in hex `0xa9a9410`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7a0151487` and is now `0x7ff7a015148a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 161, line 88: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a015148a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0xa9a9410
0xa9a9410:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015148e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/4xb 0xa9a9410
0xa9a9410:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds 177902608 (in hex `0xa9a9410`). That is the address: `0xa9a9410`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015148a` and is now `0x7ff7a015148e`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9410`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 25 of 161, line 89: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a015148e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+16>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0xa9a9414
0xa9a9414:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151493     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/4xb 0xa9a9414
0xa9a9414:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds 177902608 (in hex `0xa9a9410`). It calculates `rbx+0x4` and gets `0xa9a9414`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015148e` and is now `0x7ff7a0151493`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9414`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 26 of 161, line 90: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff7a0151493 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+21>:    call   0x7ff7a0151450 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151450     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a0151498`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff7a0151493` and is now `0x7ff7a0151450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `98 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a0151498`.

#### Step 27 of 161, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151450 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x119bcb]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151458     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151450` and is now `0x7ff7a0151458`. The instruction is 8 bytes long (`f3 0f 59 05 cb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 28 of 161, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x7ff7a0151458 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x119bbb]        # 0x7ff7a026b01b <Left_Edge>
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151460     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151458` and is now `0x7ff7a0151460`. The instruction is 8 bytes long (`f3 0f 58 05 bb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 29 of 161, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151460 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151464     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rax` was `0x1` and is now `0x28`. `rip` was `0x7ff7a0151460` and is now `0x7ff7a0151464`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 161, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151464 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x119bb7]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015146c     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151464` and is now `0x7ff7a015146c`. The instruction is 8 bytes long (`f3 0f 59 0d b7 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 31 of 161, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x7ff7a015146c <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x119bab]        # 0x7ff7a026b01f <Lower_Edge>
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151474     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015146c` and is now `0x7ff7a0151474`. The instruction is 8 bytes long (`f3 0f 10 05 ab 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 32 of 161, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7a0151474 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151478     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 380 − 0 = 380. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151474` and is now `0x7ff7a0151478`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 161, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151478 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015147d     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608            * r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** It makes a whole number from the float 380. It rounds to the nearest whole number, and `r10d` becomes 380.
- **Registers:**  `r10` was `0x0` and is now `0x17c`. `rip` was `0x7ff7a0151478` and is now `0x7ff7a015147d`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 161, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a015147d <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151498     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a0151498`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff7a015147d` and is now `0x7ff7a0151498`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `98 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 161, line 91: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff7a0151498 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+26>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015149b     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 40 (in hex `0x28`). Before, `r12d` held 75 (in hex `0x4b`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4b` and is now `0x28`. `rip` was `0x7ff7a0151498` and is now `0x7ff7a015149b`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 161, line 92: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff7a015149b <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+29>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015149e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                   * r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 380 (in hex `0x17c`). Before, `r13d` held `0x678e40`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x678e40` and is now `0x17c`. `rip` was `0x7ff7a015149b` and is now `0x7ff7a015149e`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 161, line 93: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a015149e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+32>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0xa9a9418
0xa9a9418:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514a3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/4xb 0xa9a9418
0xa9a9418:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds 177902608 (in hex `0xa9a9410`). It calculates `rbx+0x8` and gets `0xa9a9418`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015149e` and is now `0x7ff7a01514a3`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9418`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 38 of 161, line 94: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514a3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+37>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0xa9a941c
0xa9a941c:    0x00    0x00    0xc0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514a8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/4xb 0xa9a941c
0xa9a941c:    0x00    0x00    0xc0    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c00000, 0x0, 0x0, 0x0}, v2_double = {0x43c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c00000, 0x0}, uint128 = 0x43c00000}
```

- **What:** First the processor works out the address. `rbx` holds 177902608 (in hex `0xa9a9410`). It calculates `rbx+0xc` and gets `0xa9a941c`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 384. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a01514a3` and is now `0x7ff7a01514a8`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a941c`: `00 00 c0 43`. The lowest byte stands first. Reading does not change them. As a float that is 384.

#### Step 39 of 161, line 95: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff7a01514a8 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+42>:    call   0x7ff7a0151450 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151450     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a01514ad`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff7a01514a8` and is now `0x7ff7a0151450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `ad 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a01514ad`.

#### Step 40 of 161, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151450 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x119bcb]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151458     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151450` and is now `0x7ff7a0151458`. The instruction is 8 bytes long (`f3 0f 59 05 cb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 41 of 161, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x7ff7a0151458 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x119bbb]        # 0x7ff7a026b01b <Left_Edge>
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151460     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151458` and is now `0x7ff7a0151460`. The instruction is 8 bytes long (`f3 0f 58 05 bb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 42 of 161, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151460 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151464     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rip` was `0x7ff7a0151460` and is now `0x7ff7a0151464`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 161, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151464 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x119bb7]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015146c     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 384 × 0.35 = 134.4. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151464` and is now `0x7ff7a015146c`. The instruction is 8 bytes long (`f3 0f 59 0d b7 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 44 of 161, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x7ff7a015146c <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x119bab]        # 0x7ff7a026b01f <Lower_Edge>
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151474     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015146c` and is now `0x7ff7a0151474`. The instruction is 8 bytes long (`f3 0f 10 05 ab 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 45 of 161, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7a0151474 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a0151478     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0x17c              380                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** It calculates with the lowest float of each register: 380 − 134.4 = 245.6. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151474` and is now `0x7ff7a0151478`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 161, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151478 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a015147d     <Flat_Place.Flat_Pl…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608            * r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x0000000003f20080
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
```

- **What:** It makes a whole number from the float 245.6. It rounds to the nearest whole number, and `r10d` becomes 246.
- **Registers:**  `r10` was `0x17c` and is now `0xf6`. `rip` was `0x7ff7a0151478` and is now `0x7ff7a015147d`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 161, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a015147d <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514ad     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a01514ad`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff7a015147d` and is now `0x7ff7a01514ad`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `ad 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 48 of 161, line 96: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ad <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+47>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514b3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                    * r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. Before, `r11d` held 582 (in hex `0x246`). That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x246` and is now `0xff88ff39`. `rip` was `0x7ff7a01514ad` and is now `0x7ff7a01514b3`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 161, line 97: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514b3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+53>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514b9     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608            * r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0xa9a9410          177902608              r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0xff5a5446`. `rip` was `0x7ff7a01514b3` and is now `0x7ff7a01514b9`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 161, line 98: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x7ff7a01514b9 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+59>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0xa9a9438
0xa9a9438:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514be     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xff5a5446         4284109894           * eflags 0x246              [ PF ZF IF ]
  rcx 0xa9a9410          177902608              r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/8xb 0xa9a9438
0xa9a9438:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds 177902608 (in hex `0xa9a9410`). It calculates `rbx+0x28` and gets `0xa9a9438`. `cmp` compares the memory at `[rbx+Line.back]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7a01514b9` and is now `0x7ff7a01514be`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9438`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 51 of 161, line 99: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x7ff7a01514be <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514c2     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xff5a5446         4284109894             eflags 0x246              [ PF ZF IF ]
  rcx 0xa9a9410          177902608              r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is no, so it copies nothing and `r11d` keeps `0xff88ff39` (with a sign that is -7798983).
- **Registers:**  `rip` was `0x7ff7a01514be` and is now `0x7ff7a01514c2`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 161, line 100: `mov ecx, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c2 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+68>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514c5     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xff5a5446         4284109894             eflags 0x246              [ PF ZF IF ]
* rcx 0x28               40                     r10 0xf6               246                    cs     0x33               51
  rdx 0x0                0                      r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 40 (in hex `0x28`). Before, `ecx` held `0xa9a9410`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa9a9410` and is now `0x28`. `rip` was `0x7ff7a01514c2` and is now `0x7ff7a01514c5`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 161, line 101: `mov edx, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c5 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+71>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a01514c8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xff5a5446         4284109894             eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0xf6               246                    cs     0x33               51
* rdx 0x17c              380                    r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 380 (in hex `0x17c`). Before, `edx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x17c`. `rip` was `0x7ff7a01514c5` and is now `0x7ff7a01514c8`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 161, line 102: `mov r8d, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c8 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+74>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                   * r8  0x28               40                   * rip    0x7ff7a01514cb     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xff5a5446         4284109894             eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0xf6               246                    cs     0x33               51
  rdx 0x17c              380                    r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 40 (in hex `0x28`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x28`. `rip` was `0x7ff7a01514c8` and is now `0x7ff7a01514cb`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 161, line 103: `mov r9d, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514cb <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+77>:    mov    r9d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x28               40                   * rip    0x7ff7a01514ce     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608            * r9  0xf6               246                    eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0xf6               246                    cs     0x33               51
  rdx 0x17c              380                    r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x0000000003f20080    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r9d`. The number is 246 (in hex `0xf6`). Before, `r9d` held `0xff5a5446`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0xff5a5446` and is now `0xf6`. `rip` was `0x7ff7a01514cb` and is now `0x7ff7a01514ce`. The instruction is 3 bytes long (`45 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 161, line 104: `mov [rsp+32], r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ce <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+80>:    mov    DWORD PTR [rsp+0x20],r11d
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x80    0x00    0xf2    0x03
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x28               40                   * rip    0x7ff7a01514d3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0xf6               246                    eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0xf6               246                    cs     0x33               51
  rdx 0x17c              380                    r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x39    0xff    0x88    0xff
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rsp` holds 6290880 (in hex `0x5ffdc0`). It calculates `rsp+0x20` and gets `0x5ffde0`. It copies 4 bytes from `r11d` into the memory at `[rsp+32]`. The number is `0xff88ff39` (with a sign that is -7798983). Before, the memory at `[rsp+32]` held `0x3f20080`. That old number is gone now. `r11d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7a01514ce` and is now `0x7ff7a01514d3`. The instruction is 5 bytes long (`44 89 5c 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffde0` were `80 00 f2 03` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 57 of 161, line 105: `call DrawLine`

*draw the line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514d3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+85>:    call   0x7ff7a02079e0 <DrawLine>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7a04db048     140701523095624      * r8  0x959da30          156883504            * rip    0x7ff7a01514d8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608            * r9  0x959da30          156883504            * eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x9624000          157433856              cs     0x33               51
* rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43760000, 0x0, 0x0, 0x0}, v2_double = {0x43760000, 0x0}, v16_int8 = {0x0, 0x0, 0x76, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43760000, 0x0, 0x0, 0x0}, v2_int64 = {0x43760000, 0x0}, uint128 = 0x43760000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
```

- **What:** It calls a function that we did not write: `DrawLine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x28` and is now `0x7ff7a04db048`. `rcx` was `0x28` and is now `0xff`. `rdx` was `0x17c` and is now `0x7ff7a04db048`. `r8` was `0x28` and is now `0x959da30`. `r9` was `0xf6` and is now `0x959da30`. `r10` was `0xf6` and is now `0x9624000`. `rip` was `0x7ff7a01514d3` and is now `0x7ff7a01514d8`. The instruction is 5 bytes long (`e8 08 65 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 161, line 107: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514d8 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514dc     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x17c              380                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000678e40    0x000000000000004b
0x5ffe00:    0x000000000a9a9410    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290880 (in hex `0x5ffdc0`). The processor calculates 6290880 + 48 = 6290928 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdf0`. `rip` was `0x7ff7a01514d8` and is now `0x7ff7a01514dc`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 59 of 161, line 108: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514dc <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514de     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x28               40                     ds     0x2b               43
  rdi 0x2f               47                   * r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x000000000000004b    0x000000000a9a9410
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6786624 (in hex `0x678e40`). Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `r13` was `0x17c` and is now `0x678e40`. `rip` was `0x7ff7a01514dc` and is now `0x7ff7a01514de`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `40 8e 67 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 161, line 109: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514de <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514e0     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                    * r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x000000000a9a9410    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 75 (in hex `0x4b`). Then `rsp` becomes 8 larger: `0x5ffdf8` becomes `0x5ffe00`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `r12` was `0x28` and is now `0x4b`. `rip` was `0x7ff7a01514de` and is now `0x7ff7a01514e0`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `4b 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 161, line 110: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e0 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514e1     <Draw_Flat_Line.Dra…
  rbx 0xa9a9410          177902608              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 177902608 (in hex `0xa9a9410`). Then `rsp` becomes 8 larger: `0x5ffe00` becomes `0x5ffe08`.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe08`. `rip` was `0x7ff7a01514e0` and is now `0x7ff7a01514e1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe00`. There stood `10 94 9a 0a 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 62 of 161, line 111: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e1 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514ff     <Draw_All_Lines.Dra…
  rbx 0xa9a9410          177902608              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a01514ff`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe10`. `rip` was `0x7ff7a01514e1` and is now `0x7ff7a01514ff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `ff 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 161, line 131: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ff <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151503     <Draw_All_Lines.Dra…
* rbx 0xa9a9440          177902656              r9  0x959da30          156883504            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4b               75                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held 177902608 (in hex `0xa9a9410`). The processor calculates 177902608 + 48 = 177902656 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0xa9a9410` and is now `0xa9a9440`. `rip` was `0x7ff7a01514ff` and is now `0x7ff7a0151503`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 161, line 132: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff7a0151503 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151506     <Draw_All_Lines.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                    * r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 75 (in hex `0x4b`). `dec` subtracts 1, and now it holds 74 (in hex `0x4a`).
- **Registers:**  `r12` was `0x4b` and is now `0x4a`. `rip` was `0x7ff7a0151503` and is now `0x7ff7a0151506`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 161, line 133: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7a0151506 <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x7ff7a01514f7 <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514f7     <Draw_All_Lines.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a0151506` and is now `0x7ff7a01514f7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 161, line 129: `mov rcx, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514f7 <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514fa     <Draw_All_Lines.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
* rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 177902656 (in hex `0xa9a9440`). Before, `rcx` held 255 (in hex `0xff`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xff` and is now `0xa9a9440`. `rip` was `0x7ff7a01514f7` and is now `0x7ff7a01514fa`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 161, line 130: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff7a01514fa <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x7ff7a015147e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a015147e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a01514ff`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe08`. `rip` was `0x7ff7a01514fa` and is now `0x7ff7a015147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe08`, holds `ff 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a01514ff`.

#### Step 68 of 161, line 83: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a015147e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a015147f     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x000000000a9a9440    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe08` becomes `0x5ffe00`. Then the number 177902656 (in hex `0xa9a9440`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe00`. `rip` was `0x7ff7a015147e` and is now `0x7ff7a015147f`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe00`, holds `40 94 9a 0a 00 00 00 00`. As a number that is 177902656 (in hex `0xa9a9440`).

#### Step 69 of 161, line 84: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a015147f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151481     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x000000000000004a    0x000000000a9a9440
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe00` becomes `0x5ffdf8`. Then the number 74 (in hex `0x4a`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff7a015147f` and is now `0x7ff7a0151481`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `4a 00 00 00 00 00 00 00`. As a number that is 74 (in hex `0x4a`).

#### Step 70 of 161, line 85: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151481 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151483     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
0x5ffe00:    0x000000000a9a9440    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number 6786624 (in hex `0x678e40`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff7a0151481` and is now `0x7ff7a0151483`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `40 8e 67 00 00 00 00 00`. As a number that is 6786624 (in hex `0x678e40`).

#### Step 71 of 161, line 86: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151483 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151487     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504            * eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 48 = 6290880 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdc0`. `rip` was `0x7ff7a0151483` and is now `0x7ff7a0151487`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 72 of 161, line 87: `mov rbx, rcx`

*keep the line*

```text
(gdb) x/i $rip
=> 0x7ff7a0151487 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a015148a     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 177902656 (in hex `0xa9a9440`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7a0151487` and is now `0x7ff7a015148a`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 161, line 88: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a015148a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0xa9a9440
0xa9a9440:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a015148e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/4xb 0xa9a9440
0xa9a9440:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds 177902656 (in hex `0xa9a9440`). That is the address: `0xa9a9440`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015148a` and is now `0x7ff7a015148e`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9440`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 74 of 161, line 89: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a015148e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+16>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0xa9a9444
0xa9a9444:    0x00    0x00    0x00    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151493     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/4xb 0xa9a9444
0xa9a9444:    0x00    0x00    0x00    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** First the processor works out the address. `rbx` holds 177902656 (in hex `0xa9a9440`). It calculates `rbx+0x4` and gets `0xa9a9444`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 128. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015148e` and is now `0x7ff7a0151493`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9444`: `00 00 00 43`. The lowest byte stands first. Reading does not change them. As a float that is 128.

#### Step 75 of 161, line 90: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff7a0151493 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+21>:    call   0x7ff7a0151450 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151450     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a0151498`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff7a0151493` and is now `0x7ff7a0151450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `98 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a0151498`.

#### Step 76 of 161, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151450 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x119bcb]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151458     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151450` and is now `0x7ff7a0151458`. The instruction is 8 bytes long (`f3 0f 59 05 cb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 77 of 161, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x7ff7a0151458 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x119bbb]        # 0x7ff7a026b01b <Left_Edge>
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151460     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151458` and is now `0x7ff7a0151460`. The instruction is 8 bytes long (`f3 0f 58 05 bb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 78 of 161, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151460 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151464     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rax` was `0x7ff7a04db048` and is now `0x6b`. `rip` was `0x7ff7a0151460` and is now `0x7ff7a0151464`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 161, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151464 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x119bb7]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015146c     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 128 × 0.35 = 44.8. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151464` and is now `0x7ff7a015146c`. The instruction is 8 bytes long (`f3 0f 59 0d b7 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 80 of 161, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x7ff7a015146c <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x119bab]        # 0x7ff7a026b01f <Lower_Edge>
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151474     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015146c` and is now `0x7ff7a0151474`. The instruction is 8 bytes long (`f3 0f 10 05 ab 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 81 of 161, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7a0151474 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151478     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** It calculates with the lowest float of each register: 380 − 44.8 = 335.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151474` and is now `0x7ff7a0151478`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 161, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151478 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015147d     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656            * r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a0151498    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
```

- **What:** It makes a whole number from the float 335.2. It rounds to the nearest whole number, and `r10d` becomes 335.
- **Registers:**  `r10` was `0x9624000` and is now `0x14f`. `rip` was `0x7ff7a0151478` and is now `0x7ff7a015147d`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 161, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a015147d <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151498     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a0151498`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff7a015147d` and is now `0x7ff7a0151498`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `98 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 161, line 91: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff7a0151498 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+26>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015149b     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                    * r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 107 (in hex `0x6b`). Before, `r12d` held 74 (in hex `0x4a`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4a` and is now `0x6b`. `rip` was `0x7ff7a0151498` and is now `0x7ff7a015149b`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 161, line 92: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff7a015149b <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+29>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015149e     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                   * r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 335 (in hex `0x14f`). Before, `r13d` held `0x678e40`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x678e40` and is now `0x14f`. `rip` was `0x7ff7a015149b` and is now `0x7ff7a015149e`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 161, line 93: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a015149e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+32>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0xa9a9448
0xa9a9448:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514a3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/4xb 0xa9a9448
0xa9a9448:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds 177902656 (in hex `0xa9a9440`). It calculates `rbx+0x8` and gets `0xa9a9448`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015149e` and is now `0x7ff7a01514a3`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9448`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 87 of 161, line 94: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514a3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+37>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0xa9a944c
0xa9a944c:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514a8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/4xb 0xa9a944c
0xa9a944c:    0x00    0x00    0x80    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds 177902656 (in hex `0xa9a9440`). It calculates `rbx+0xc` and gets `0xa9a944c`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a01514a3` and is now `0x7ff7a01514a8`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a944c`: `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 88 of 161, line 95: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff7a01514a8 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+42>:    call   0x7ff7a0151450 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151450     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a01514ad`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff7a01514a8` and is now `0x7ff7a0151450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `ad 14 15 a0 f7 7f 00 00`. As a number that is `0x7ff7a01514ad`.

#### Step 89 of 161, line 64: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151450 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x119bcb]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151458     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151450` and is now `0x7ff7a0151458`. The instruction is 8 bytes long (`f3 0f 59 05 cb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 90 of 161, line 65: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x7ff7a0151458 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x119bbb]        # 0x7ff7a026b01b <Left_Edge>
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151460     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01b
0x7ff7a026b01b <Left_Edge>:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151458` and is now `0x7ff7a0151460`. The instruction is 8 bytes long (`f3 0f 58 05 bb 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 91 of 161, line 66: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151460 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151464     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rip` was `0x7ff7a0151460` and is now `0x7ff7a0151464`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 161, line 67: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x7ff7a0151464 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x119bb7]        # 0x7ff7a026b023 <Small>
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015146c     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b023
0x7ff7a026b023 <Small>:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b023`. That is the place that we call `Small`. It calculates with the lowest float of each register: 256 × 0.35 = 89.6. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151464` and is now `0x7ff7a015146c`. The instruction is 8 bytes long (`f3 0f 59 0d b7 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b023` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 93 of 161, line 68: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x7ff7a015146c <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x119bab]        # 0x7ff7a026b01f <Lower_Edge>
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151474     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/4xb 0x7ff7a026b01f
0x7ff7a026b01f <Lower_Edge>:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a026b01f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7a015146c` and is now `0x7ff7a0151474`. The instruction is 8 bytes long (`f3 0f 10 05 ab 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a026b01f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 94 of 161, line 69: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7a0151474 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a0151478     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x14f              335                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b33333, 0x0, 0x0, 0x0}, v2_double = {0x42b33333, 0x0}, v16_int8 = {0x33, 0x33, 0xb3, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x42b3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b33333, 0x0, 0x0, 0x0}, v2_int64 = {0x42b33333, 0x0}, uint128 = 0x42b33333}
```

- **What:** It calculates with the lowest float of each register: 380 − 89.6 = 290.4. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7a0151474` and is now `0x7ff7a0151478`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 161, line 70: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7a0151478 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a015147d     <Flat_Place.Flat_Pl…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656            * r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7a01514ad    0x0000000000000000
0x5ffdc8:    0x0000000000000000    0x0000000000000000
0x5ffdd8:    0x0000000000000000    0x00000000ff88ff39
0x5ffde8:    0x00007ffc11f92f5b    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43913333, 0x0, 0x0, 0x0}, v2_double = {0x43913333, 0x0}, v16_int8 = {0x33, 0x33, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43913333, 0x0, 0x0, 0x0}, v2_int64 = {0x43913333, 0x0}, uint128 = 0x43913333}
```

- **What:** It makes a whole number from the float 290.4. It rounds to the nearest whole number, and `r10d` becomes 290.
- **Registers:**  `r10` was `0x14f` and is now `0x122`. `rip` was `0x7ff7a0151478` and is now `0x7ff7a015147d`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 161, line 71: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a015147d <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514ad     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a01514ad`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff7a015147d` and is now `0x7ff7a01514ad`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `ad 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 97 of 161, line 96: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ad <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+47>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514b3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7a01514ad` and is now `0x7ff7a01514b3`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 161, line 97: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514b3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+53>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514b9     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656            * r9  0xff5a5446         4284109894             eflags 0x206              [ PF IF ]
  rcx 0xa9a9440          177902656              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x959da30`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x959da30` and is now `0xff5a5446`. `rip` was `0x7ff7a01514b3` and is now `0x7ff7a01514b9`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 161, line 98: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x7ff7a01514b9 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+59>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0xa9a9468
0xa9a9468:    0x10    0x79    0x71    0x09    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514be     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0xff5a5446         4284109894           * eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/8xb 0xa9a9468
0xa9a9468:    0x10    0x79    0x71    0x09    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds 177902656 (in hex `0xa9a9440`). It calculates `rbx+0x28` and gets `0xa9a9468`. `cmp` compares the memory at `[rbx+Line.back]`, which holds 158431504 (in hex `0x9717910`), with the number `0`. Secretly it subtracts: 158431504 − 0 = 158431504. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7a01514b9` and is now `0x7ff7a01514be`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a9468`: `10 79 71 09 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 158431504 (in hex `0x9717910`).

#### Step 100 of 161, line 99: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x7ff7a01514be <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514c2     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0xff5a5446         4284109894             eflags 0x202              [ IF ]
  rcx 0xa9a9440          177902656              r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624      * r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is yes, so it copies `0xff5a5446` (with a sign that is -10857402) from `r9d` into `r11d`.
- **Registers:**  `r11` was `0xff88ff39` and is now `0xff5a5446`. `rip` was `0x7ff7a01514be` and is now `0x7ff7a01514c2`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 161, line 100: `mov ecx, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c2 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+68>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514c5     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0xff5a5446         4284109894             eflags 0x202              [ IF ]
* rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 107 (in hex `0x6b`). Before, `ecx` held `0xa9a9440`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa9a9440` and is now `0x6b`. `rip` was `0x7ff7a01514c2` and is now `0x7ff7a01514c5`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 161, line 101: `mov edx, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c5 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+71>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x959da30          156883504            * rip    0x7ff7a01514c8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0xff5a5446         4284109894             eflags 0x202              [ IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
* rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 335 (in hex `0x14f`). Before, `edx` held `0xa04db048`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ff7a04db048` and is now `0x14f`. `rip` was `0x7ff7a01514c5` and is now `0x7ff7a01514c8`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 161, line 102: `mov r8d, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514c8 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+74>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                  * r8  0x6b               107                  * rip    0x7ff7a01514cb     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0xff5a5446         4284109894             eflags 0x202              [ IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 107 (in hex `0x6b`). Before, `r8d` held `0x959da30`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x959da30` and is now `0x6b`. `rip` was `0x7ff7a01514c8` and is now `0x7ff7a01514cb`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 161, line 103: `mov r9d, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x7ff7a01514cb <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+77>:    mov    r9d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x6b               107                  * rip    0x7ff7a01514ce     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656            * r9  0x122              290                    eflags 0x202              [ IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff88ff39    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r9d`. The number is 290 (in hex `0x122`). Before, `r9d` held `0xff5a5446`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0xff5a5446` and is now `0x122`. `rip` was `0x7ff7a01514cb` and is now `0x7ff7a01514ce`. The instruction is 3 bytes long (`45 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 161, line 104: `mov [rsp+32], r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ce <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+80>:    mov    DWORD PTR [rsp+0x20],r11d
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r8  0x6b               107                  * rip    0x7ff7a01514d3     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x122              290                    eflags 0x202              [ IF ]
  rcx 0x6b               107                    r10 0x122              290                    cs     0x33               51
  rdx 0x14f              335                    r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff5a5446    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x46    0x54    0x5a    0xff
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rsp` holds 6290880 (in hex `0x5ffdc0`). It calculates `rsp+0x20` and gets `0x5ffde0`. It copies 4 bytes from `r11d` into the memory at `[rsp+32]`. The number is `0xff5a5446` (with a sign that is -10857402). Before, the memory at `[rsp+32]` held `0xff88ff39`. That old number is gone now. `r11d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7a01514ce` and is now `0x7ff7a01514d3`. The instruction is 5 bytes long (`44 89 5c 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffde0` were `39 ff 88 ff` and are now `46 54 5a ff`. The lowest byte stands first. As a number that is `0xff5a5446` (with a sign that is -10857402).

#### Step 106 of 161, line 105: `call DrawLine`

*draw the line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514d3 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+85>:    call   0x7ff7a02079e0 <DrawLine>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7a04db048     140701523095624      * r8  0x959da30          156883504            * rip    0x7ff7a01514d8     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656            * r9  0x959da30          156883504            * eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x9624000          157433856              cs     0x33               51
* rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000000    0x0000000000000000
0x5ffdd0:    0x0000000000000000    0x0000000000000000
0x5ffde0:    0x00000000ff5a5446    0x00007ffc11f92f5b
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43910000, 0x0, 0x0, 0x0}, v2_double = {0x43910000, 0x0}, v16_int8 = {0x0, 0x0, 0x91, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4391, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43910000, 0x0, 0x0, 0x0}, v2_int64 = {0x43910000, 0x0}, uint128 = 0x43910000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
```

- **What:** It calls a function that we did not write: `DrawLine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6b` and is now `0x7ff7a04db048`. `rcx` was `0x6b` and is now `0xff`. `rdx` was `0x14f` and is now `0x7ff7a04db048`. `r8` was `0x6b` and is now `0x959da30`. `r9` was `0x122` and is now `0x959da30`. `r10` was `0x122` and is now `0x9624000`. `rip` was `0x7ff7a01514d3` and is now `0x7ff7a01514d8`. The instruction is 5 bytes long (`e8 08 65 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 161, line 107: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514d8 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514dc     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x14f              335                    es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000678e40    0x000000000000004a
0x5ffe00:    0x000000000a9a9440    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290880 (in hex `0x5ffdc0`). The processor calculates 6290880 + 48 = 6290928 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdf0`. `rip` was `0x7ff7a01514d8` and is now `0x7ff7a01514dc`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 108 of 161, line 108: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514dc <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514de     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x6b               107                    ds     0x2b               43
  rdi 0x2f               47                   * r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x000000000000004a    0x000000000a9a9440
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6786624 (in hex `0x678e40`). Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `r13` was `0x14f` and is now `0x678e40`. `rip` was `0x7ff7a01514dc` and is now `0x7ff7a01514de`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `40 8e 67 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 161, line 109: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514de <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514e0     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                    * r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x000000000a9a9440    0x00007ff7a01514ff
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 74 (in hex `0x4a`). Then `rsp` becomes 8 larger: `0x5ffdf8` becomes `0x5ffe00`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `r12` was `0x6b` and is now `0x4a`. `rip` was `0x7ff7a01514de` and is now `0x7ff7a01514e0`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `4a 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 110 of 161, line 110: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e0 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514e1     <Draw_Flat_Line.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7a01514ff    0x000000000000002f
0x5ffe18:    0x00007ff7a01538c6    0x0000000000004100
0x5ffe28:    0x00007ff7a04e3490    0x0000000000678e40
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 177902656 (in hex `0xa9a9440`). Then `rsp` becomes 8 larger: `0x5ffe00` becomes `0x5ffe08`.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe08`. `rip` was `0x7ff7a01514e0` and is now `0x7ff7a01514e1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe00`. There stood `40 94 9a 0a 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 161, line 111: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a01514e1 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514ff     <Draw_All_Lines.Dra…
  rbx 0xa9a9440          177902656              r9  0x959da30          156883504              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a01514ff`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe10`. `rip` was `0x7ff7a01514e1` and is now `0x7ff7a01514ff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `ff 14 15 a0 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 112 of 161, line 131: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x7ff7a01514ff <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151503     <Draw_All_Lines.Dra…
* rbx 0xa9a9470          177902704              r9  0x959da30          156883504            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x4a               74                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held 177902656 (in hex `0xa9a9440`). The processor calculates 177902656 + 48 = 177902704 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0xa9a9440` and is now `0xa9a9470`. `rip` was `0x7ff7a01514ff` and is now `0x7ff7a0151503`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 161, line 132: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff7a0151503 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a0151506     <Draw_All_Lines.Dra…
  rbx 0xa9a9470          177902704              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                    * r12 0x49               73                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 74 (in hex `0x4a`). `dec` subtracts 1, and now it holds 73 (in hex `0x49`).
- **Registers:**  `r12` was `0x4a` and is now `0x49`. `rip` was `0x7ff7a0151503` and is now `0x7ff7a0151506`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 161, line 133: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7a0151506 <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x7ff7a01514f7 <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a01514f7     <Draw_All_Lines.Dra…
  rbx 0xa9a9470          177902704              r9  0x959da30          156883504              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff5a5446         4284109894             ss     0x2b               43
  rsi 0x1                1                      r12 0x49               73                     ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002f    0x00007ff7a01538c6
0x5ffe20:    0x0000000000004100    0x00007ff7a04e3490
0x5ffe30:    0x0000000000678e40    0x0000000000000001
0x5ffe40:    0x00007ff7a04e3490    0x00007ff7a01515c7
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a0151506` and is now `0x7ff7a01514f7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-137
(gdb) continue
```

#### Step 115 of 161, line 135: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a0151508 <Draw_All_Lines.Draw_All_Lines_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a04db048     140701523095624        r8  0x959da30          156883504            * rip    0x7ff7a015150c     <Draw_All_Lines.Dra…
  rbx 0xa9aa220          177906208              r9  0x959da30          156883504            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9624000          157433856              cs     0x33               51
  rdx 0x7ff7a04db048     140701523095624        r11 0xff88ff39         4287168313             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678e40           6786624                es     0x2b               43
  rbp 0x7ff7a04e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x685f50           6840144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff7a04e3490
0x5ffe48:    0x00007ff7a01515c7    0x00007ff7a04e3490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
(gdb) x/39xb 0x7ff7a026b000
0x7ff7a026b000 <__data_start__>:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x7ff7a026b008 <File_Map+4>:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x7ff7a026b010 <File_Map+12>:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x7ff7a026b018 <Name_Of_Map+3>:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x7ff7a026b020 <Lower_Edge+1>:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 40 = 6291000 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe38`. `rip` was `0x7ff7a0151508` and is now `0x7ff7a015150c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

**This page shows the steps 98 to 127 of the 127 steps of `above`.** You find all of them in the extra book [55-map.pdf](../textbook/steps/55-map.pdf).

**This page shows the steps 1 to 115 of the 161 steps of `things`.** You find all of them in the extra book [55-map.pdf](../textbook/steps/55-map.pdf).

---

## More Programs

The extra book [55-map.pdf](../textbook/steps/55-map.pdf) shows the steps of the other programs of this chapter, too: `actions` (133), `broken` (127), `fixed` (127), `rooms` (222), `walker` (220).

[Back to Week 79](WEEK079.md)
