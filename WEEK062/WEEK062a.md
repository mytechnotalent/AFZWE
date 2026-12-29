# Week 62a: Every Line and Every Step in GDB

This is the second notebook of [Week 62](WEEK062.md), *SSE: Horizontal Sums, Measuring Speed and Data That Fits*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 61a](../WEEK061/WEEK061a.md) has stopped. There you also find the source code of `race`, and the way into `gdb`.

#### Step 73 of 84, line 144: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff652c21521 <main.main_Show+26>:    lea    rcx,[rip+0x1ad8]        # 0x7ff652c23000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xae               174                    r8  0x4130000000000000 4697254411347427328  * rip    0x7ff652c21528     <main.main_Show+33>
  rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
* rcx 0x7ff652c23000     140695927140352        r10 0x1                1                      cs     0x33               51
  rdx 0x4130000000000000 4697254411347427328    r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c23000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7d0` and is now `0x7ff652c23000`. `rip` was `0x7ff652c21521` and is now `0x7ff652c21528`. The instruction is 7 bytes long (`48 8d 0d d8 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 84, line 145: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff652c21528 <main.main_Show+33>:    call   0x7ff652c226a0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x29               41                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c2152d     <main.main_Show+38>
  rbx 0xae               174                  * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x4130000000000000
0x5ffe60:    0x4130000000000000    0x0000000000000a53
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e48eb0f, 0x0, 0x0}, v2_double = {0x3e48eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x48, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e48eb0f, 0x0, 0x0}, v2_int64 = {0x3e48eb0fd5facdae, 0x0}, uint128 = 0x3e48eb0fd5facdae}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e48eb0f, 0x0, 0x0}, v2_double = {0x3e48eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x48, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e48, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e48eb0f, 0x0, 0x0}, v2_int64 = {0x3e48eb0fd5facdae, 0x0}, uint128 = 0x3e48eb0fd5facdae}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xae` and is now `0x29`. `rcx` was `0x7ff652c23000` and is now `0x5ffda0`. `rdx` was `0x4130000000000000` and is now `0x10000`. `r8` was `0x4130000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0xa53` and is now `0x2042`. `r10` was `0x1` and is now `0x5ff870`. `r11` was `0x5ac3750595` and is now `0x5ffca0`. `rip` was `0x7ff652c21528` and is now `0x7ff652c2152d`. The instruction is 5 bytes long (`e8 73 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 84, line 146: `lea rcx, [Text_Time]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff652c2152d <main.main_Show+38>:    lea    rcx,[rip+0x1af0]        # 0x7ff652c23024 <Text_Time>
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21534     <main.main_Show+45>
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff652c23024     140695927140388        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x4130000000000000
0x5ffe60:    0x4130000000000000    0x0000000000000a53
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c23024` goes into `rcx`. This is the address of `Text_Time`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff652c23024`. `rip` was `0x7ff652c2152d` and is now `0x7ff652c21534`. The instruction is 7 bytes long (`48 8d 0d f0 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 84, line 147: `mov edx, r13d`

*load the first time*

```text
(gdb) x/i $rip
=> 0x7ff652c21534 <main.main_Show+45>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21537     <main.main_Show+48>
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff652c23024     140695927140388        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x101              257                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x4130000000000000
0x5ffe60:    0x4130000000000000    0x0000000000000a53
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 257 (in hex `0x101`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x101`. `rip` was `0x7ff652c21534` and is now `0x7ff652c21537`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 84, line 148: `mov r8d, ebx`

*load the second time*

```text
(gdb) x/i $rip
=> 0x7ff652c21537 <main.main_Show+48>:    mov    r8d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x29               41                   * r8  0xae               174                  * rip    0x7ff652c2153a     <main.main_Show+51>
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff652c23024     140695927140388        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x101              257                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x4130000000000000
0x5ffe60:    0x4130000000000000    0x0000000000000a53
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r8d`. The number is 174 (in hex `0xae`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xae`. `rip` was `0x7ff652c21537` and is now `0x7ff652c2153a`. The instruction is 3 bytes long (`41 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 84, line 149: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff652c2153a <main.main_Show+51>:    call   0x7ff652c226a0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c2153f     <main.main_Pop_Regi…
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000101
0x5ffe60:    0x00000000000000ae    0x0000000000002042
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x29` and is now `0x19`. `rcx` was `0x7ff652c23024` and is now `0x5ffda0`. `rdx` was `0x101` and is now `0x10000`. `r8` was `0xae` and is now `0x7ffffffffffffffc`. `r10` was `0x5ff870` and is now `0x5ffa6d`. `rip` was `0x7ff652c2153a` and is now `0x7ff652c2153f`. The instruction is 5 bytes long (`e8 61 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 84, line 151: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff652c2153f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21541     <main.main_Pop_Regi…
  rbx 0xae               174                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000101
0x5ffe60:    0x00000000000000ae    0x0000000000002042
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 25 (in hex `0x19`).
- **Registers:**  `rax` was `0x19` and is now `0x0`. `rip` was `0x7ff652c2153f` and is now `0x7ff652c21541`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 84, line 152: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21541 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21545     <main.main_Pop_Regi…
  rbx 0xae               174                    r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652c21550
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff652c21541` and is now `0x7ff652c21545`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 81 of 84, line 153: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21545 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21547     <main.main_Pop_Regi…
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                   * r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff653027050
0x5ffe88:    0x00007ff652c210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff652c21550    0x00000000005ffedc
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7112768 (in hex `0x6c8840`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x101` and is now `0x6c8840`. `rip` was `0x7ff652c21545` and is now `0x7ff652c21547`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `40 88 6c 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 84, line 154: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21547 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c21549     <main.main_Pop_Regi…
  rbx 0xae               174                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652c21550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff652c21547` and is now `0x7ff652c21549`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 84, line 155: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21549 <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c2154a     <main.main_Pop_Regi…
* rbx 0x7ff653027050     140695931351120        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff652c210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff652c21550    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff653027050`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xae` and is now `0x7ff653027050`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff652c21549` and is now `0x7ff652c2154a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 70 02 53 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 84, line 156: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff652c2154a <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff652c210c9     <__tmainCRTStartup+…
  rbx 0x7ff653027050     140695931351120        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652c21550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff652c210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff652c2154a` and is now `0x7ff652c210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 c2 52 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `bright.asm`: the source code

```nasm
;
; FILE: bright.asm
;
; DESCRIPTION:
; Makes 16 points of a picture brighter.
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
  align     16                                                  ; begin at a multiple of 16
Points:
  db        0, 20, 40, 60, 80, 100, 120, 140                    ; first 8 points
  db        160, 180, 200, 210, 220, 230, 240, 255              ; last 8 points
More:
  times     16 db 50                                            ; add 50 to every point
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 50 to 16 bytes, and stops at 255.
;
; @details paddusb means: add bytes without a sign and saturate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movdqa    xmm0, [Points]                                      ; load 16 points at once
  paddusb   xmm0, [More]                                        ; add 50 to each of them
  movdqa    [Points], xmm0                                      ; store 16 points at once
  xor       ebx, ebx                                            ; begin with point 0
.main_Next:
  lea       rax, [Points]                                       ; load address of the points
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one point
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 16                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                    | **What it does**                                             |
| -------- | ------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                             | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                            | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `align 16`                                  | It leaves bytes empty until the address is divisible by 16.  |
| 25       | `Points:`                                   | A name for the memory that follows. In the code, `Points` is the address of its first byte, and `[Points]` is what lies there. |
| 26       | `db 0, 20, 40, 60, 80, 100, 120, 140`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 160, 180, 200, 210, 220, 230, 240, 255` | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 28       | `More:`                                     | A name for the memory that follows. In the code, `More` is the address of its first byte, and `[More]` is what lies there. |
| 29       | `times 16 db 50`                            | It writes a number into memory. `db` means 1 byte for each number. `times 16` does it 16 times. |
| 30       | `Form:`                                     | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "%d ", 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `section .text`                             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                     | The function `main` begins here. What it does: Adds 50 to 16 bytes, and stops at 255. |
| 48       | `.main_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `sub rsp, 32`                               | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 51       | `movdqa xmm0, [Points]`                     | It copies 16 bytes from the memory at the place that is called `Points` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 52       | `paddusb xmm0, [More]`                      | It adds 16 bytes to the 16 bytes in `xmm0`, all at once. A sum above 255 stays at 255. No flag changes. |
| 53       | `movdqa [Points], xmm0`                     | It copies 16 bytes from `xmm0` into the memory at the place that is called `Points`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 54       | `xor ebx, ebx`                              | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 55       | `.main_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 56       | `lea rax, [Points]`                         | It works out the address of `Points` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `lea rcx, [Form]`                           | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `movzx edx, byte [rax+rbx]`                 | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 59       | `call printf`                               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 60       | `inc ebx`                                   | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 61       | `cmp ebx, 16`                               | It compares the number in `ebx` (4 bytes) with the number 16. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 62       | `jl .main_Next`                             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 63       | `mov ecx, 10`                               | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 64       | `call putchar`                              | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 65       | `.main_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 66       | `xor eax, eax`                              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `add rsp, 32`                               | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 68       | `pop rbx`                                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 69       | `ret`                                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `bright` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK062
PS> nasm -f win64 bright.asm
PS> gcc bright.obj -o bright.exe
PS> gdb -q .\bright.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff60e2a1450 in main ()
(gdb) x/i $rip
=> 0x7ff60e2a1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 62 bright
```

#### Step 1 of 124, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a1451     <main+1>
  rbx 0x7ff60e2a7040     140694776344640        r9  0x64b568           6600040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60e2a14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff60e2a7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff60e2a1450` and is now `0x7ff60e2a1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 2a 0e f6 7f 00 00`. As a number that is `0x7ff60e2a7040`.

#### Step 2 of 124, line 50: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a1455     <main+5>
  rbx 0x7ff60e2a7040     140694776344640        r9  0x64b568           6600040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff60e2a1451` and is now `0x7ff60e2a1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 124, line 51: `movdqa xmm0, [Points]`

*load 16 points at once*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1455 <main+5>:    movdqa xmm0,XMMWORD PTR [rip+0x1ba3]        # 0x7ff60e2a3000 <__data_start__>
(gdb) x/16xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a145d     <main+13>
  rbx 0x7ff60e2a7040     140694776344640        r9  0x64b568           6600040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v8_half = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v4_float = {0x3c281400, 0x8c786450, 0xd2c8b4a0, 0xfff0e6dc}, v2_double = {0x8c7864503c281400, 0xfff0e6dcd2c8b4a0}, v16_int8 = {0x0, 0x14, 0x28, 0x3c, 0x50, 0x64, 0x78, 0x8c, 0xa0, 0xb4, 0xc8, 0xd2, 0xdc, 0xe6, 0xf0, 0xff}, v8_int16 = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v4_int32 = {0x3c281400, 0x8c786450, 0xd2c8b4a0, 0xfff0e6dc}, v2_int64 = {0x8c7864503c281400, 0xfff0e6dcd2c8b4a0}, uint128 = 0xfff0e6dcd2c8b4a08c7864503c281400}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff60e2a3000`. That is the place that we call `Points`. It copies 16 bytes at once from the memory at `[Points]` into `xmm0`. These are the bytes, each as a number from 0 to 255: ` 0 20 40 60 80 100 120 140 160 180 200 210 220 230 240 255` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x7ff60e2a1455` and is now `0x7ff60e2a145d`. The instruction is 8 bytes long (`66 0f 6f 05 a3 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3000` (`Points`): `00 14 28 3c 50 64 78 8c a0 b4 c8 d2 dc e6 f0 ff`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 124, line 52: `paddusb xmm0, [More]`

*add 50 to each of them*

```text
(gdb) x/i $rip
=> 0x7ff60e2a145d <main+13>:    paddusb xmm0,XMMWORD PTR [rip+0x1bab]        # 0x7ff60e2a3010 <More>
(gdb) x/16xb 0x7ff60e2a3010
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a1465     <main+21>
  rbx 0x7ff60e2a7040     140694776344640        r9  0x64b568           6600040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff60e2a3010
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v8_half = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_float = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_double = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, v16_int8 = {0x32, 0x46, 0x5a, 0x6e, 0x82, 0x96, 0xaa, 0xbe, 0xd2, 0xe6, 0xfa, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_int16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_int32 = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_int64 = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, uint128 = 0xfffffffffffae6d2beaa96826e5a4632}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff60e2a3010`. That is the place that we call `More`. It adds 16 pairs of bytes at once. A result above 255 stays at 255. That is what the `us` in the name means: unsigned, with saturation. ` 0 20 40 60 80 100 120 140 160 180 200 210 220 230 240 255 first 50 50 50 50 50 50 50 50 50 50 50 50 50 50 50 50 second 50 70 90 110 130 150 170 190 210 230 250 255 255 255 255 255 result`
- **Registers:**  `rip` was `0x7ff60e2a145d` and is now `0x7ff60e2a1465`. The instruction is 8 bytes long (`66 0f dc 05 ab 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3010` (`More`): `32 32 32 32 32 32 32 32 32 32 32 32 32 32 32 32`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 124, line 53: `movdqa [Points], xmm0`

*store 16 points at once*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1465 <main+21>:    movdqa XMMWORD PTR [rip+0x1b93],xmm0        # 0x7ff60e2a3000 <__data_start__>
(gdb) x/16xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x7ff60e2a3008 <__data_start__+8>:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a146d     <main+29>
  rbx 0x7ff60e2a7040     140694776344640        r9  0x64b568           6600040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v8_half = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_float = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_double = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, v16_int8 = {0x32, 0x46, 0x5a, 0x6e, 0x82, 0x96, 0xaa, 0xbe, 0xd2, 0xe6, 0xfa, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_int16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_int32 = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_int64 = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, uint128 = 0xfffffffffffae6d2beaa96826e5a4632}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff60e2a3000`. That is the place that we call `Points`. It copies 16 bytes at once from `xmm0` into the memory at `[Points]`. These are the bytes, each as a number from 0 to 255: ` 50 70 90 110 130 150 170 190 210 230 250 255 255 255 255 255` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x7ff60e2a1465` and is now `0x7ff60e2a146d`. The instruction is 8 bytes long (`66 0f 7f 05 93 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff60e2a3000` (`Points`) were `00 14 28 3c 50 64 78 8c a0 b4 c8 d2 dc e6 f0 ff` and are now `32 46 5a 6e 82 96 aa be d2 e6 fa ff ff ff ff ff`. The lowest byte stands first.

#### Step 6 of 124, line 54: `xor ebx, ebx`

*begin with point 0*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146d <main+29>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a7170     140694776344944        r8  0x64b8d0           6600912              * rip    0x7ff60e2a146f     <main.main_Next>
* rbx 0x0                0                      r9  0x64b568           6600040              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held 237662272 (in hex `0xe2a7040`).
- **Registers:**  `rbx` was `0x7ff60e2a7040` and is now `0x0`. `rip` was `0x7ff60e2a146d` and is now `0x7ff60e2a146f`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x64b8d0           6600912              * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x0                0                      r9  0x64b568           6600040                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x7ff60e2a7170` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x64b8d0           6600912              * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x0                0                      r9  0x64b568           6600040                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x7a0959534400     134180571923456        cs     0x33               51
  rdx 0x648630           6587952                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x64b8d0           6600912              * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x0                0                      r9  0x64b568           6600040                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x7a0959534400     134180571923456        cs     0x33               51
* rdx 0x32               50                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60e2a7040
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x7ff60e2a3000`. That is the place that we call `Points`. It takes the small number 50 (in hex `0x32`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 50 (in hex `0x32`).
- **Registers:**  `rdx` was `0x648630` and is now `0x32`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3000` (`Points`): `32`. The lowest byte stands first. Reading does not change them.

#### Step 10 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x3`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x32` and is now `0x10000`. `r8` was `0x64b8d0` and is now `0x7ffffffffffffffc`. `r9` was `0x64b568` and is now `0x2042`. `r10` was `0x7a0959534400` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 16 (in hex `0x10`). Secretly it subtracts: 1 − 16 = -15. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3001
0x7ff60e2a3001 <__data_start__+1>:    0x46
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x1                1                      cs     0x33               51
* rdx 0x46               70                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000032
0x5ffe70:    0x000000000064b8d0    0x000000000064b568
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3001
0x7ff60e2a3001 <__data_start__+1>:    0x46
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x7ff60e2a3001`. That is the place that we call `Points+1`. It takes the small number 70 (in hex `0x46`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 70 (in hex `0x46`).
- **Registers:**  `rdx` was `0x10000` and is now `0x46`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3001` (`Points+1`): `46`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x3`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x46` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa7e`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 16 (in hex `0x10`). Secretly it subtracts: 2 − 16 = -14. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3002
0x7ff60e2a3002 <__data_start__+2>:    0x5a
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x5a               90                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000046
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3002
0x7ff60e2a3002 <__data_start__+2>:    0x5a
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x7ff60e2a3002`. That is the place that we call `Points+2`. It takes the small number 90 (in hex `0x5a`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 90 (in hex `0x5a`).
- **Registers:**  `rdx` was `0x10000` and is now `0x5a`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3002` (`Points+2`): `5a`. The lowest byte stands first. Reading does not change them.

#### Step 24 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x3`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x5a` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number 16 (in hex `0x10`). Secretly it subtracts: 3 − 16 = -13. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3003
0x7ff60e2a3003 <__data_start__+3>:    0x6e
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x6e               110                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000005a
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3003
0x7ff60e2a3003 <__data_start__+3>:    0x6e
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x7ff60e2a3003`. That is the place that we call `Points+3`. It takes the small number 110 (in hex `0x6e`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 110 (in hex `0x6e`).
- **Registers:**  `rdx` was `0x10000` and is now `0x6e`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3003` (`Points+3`): `6e`. The lowest byte stands first. Reading does not change them.

#### Step 31 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x6e` and is now `0x10000`. `r10` was `0x5ffa7e` and is now `0x5ffa7d`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 16 (in hex `0x10`). Secretly it subtracts: 4 − 16 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3004
0x7ff60e2a3004 <__data_start__+4>:    0x82
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x82               130                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000006e
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3004
0x7ff60e2a3004 <__data_start__+4>:    0x82
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `4`. It calculates `rax+rbx` and gets `0x7ff60e2a3004`. That is the place that we call `Points+4`. It takes the small number `0x82` (with a sign that is -126) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 130 (in hex `0x82`).
- **Registers:**  `rdx` was `0x10000` and is now `0x82`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3004` (`Points+4`): `82`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x82` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rbx` was `0x4` and is now `0x5`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number 16 (in hex `0x10`). Secretly it subtracts: 5 − 16 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3005
0x7ff60e2a3005 <__data_start__+5>:    0x96
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x96               150                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000082
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3005
0x7ff60e2a3005 <__data_start__+5>:    0x96
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `5`. It calculates `rax+rbx` and gets `0x7ff60e2a3005`. That is the place that we call `Points+5`. It takes the small number `0x96` (with a sign that is -106) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 150 (in hex `0x96`).
- **Registers:**  `rdx` was `0x10000` and is now `0x96`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3005` (`Points+5`): `96`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0x96` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rbx` was `0x5` and is now `0x6`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `6`, with the number 16 (in hex `0x10`). Secretly it subtracts: 6 − 16 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3006
0x7ff60e2a3006 <__data_start__+6>:    0xaa
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xaa               170                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000096
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3006
0x7ff60e2a3006 <__data_start__+6>:    0xaa
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `6`. It calculates `rax+rbx` and gets `0x7ff60e2a3006`. That is the place that we call `Points+6`. It takes the small number `0xaa` (with a sign that is -86) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 170 (in hex `0xaa`).
- **Registers:**  `rdx` was `0x10000` and is now `0xaa`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3006` (`Points+6`): `aa`. The lowest byte stands first. Reading does not change them.

#### Step 52 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xaa` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x7                7                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `rbx` was `0x6` and is now `0x7`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `7`, with the number 16 (in hex `0x10`). Secretly it subtracts: 7 − 16 = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3007
0x7ff60e2a3007 <__data_start__+7>:    0xbe
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x7                7                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xbe               190                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000aa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3007
0x7ff60e2a3007 <__data_start__+7>:    0xbe
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `7`. It calculates `rax+rbx` and gets `0x7ff60e2a3007`. That is the place that we call `Points+7`. It takes the small number `0xbe` (with a sign that is -66) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 190 (in hex `0xbe`).
- **Registers:**  `rdx` was `0x10000` and is now `0xbe`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3007` (`Points+7`): `be`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x7                7                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xbe` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x8                8                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `rbx` was `0x7` and is now `0x8`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `8`, with the number 16 (in hex `0x10`). Secretly it subtracts: 8 − 16 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3008
0x7ff60e2a3008 <__data_start__+8>:    0xd2
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x8                8                      r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xd2               210                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000be
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3008
0x7ff60e2a3008 <__data_start__+8>:    0xd2
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `8`. It calculates `rax+rbx` and gets `0x7ff60e2a3008`. That is the place that we call `Points+8`. It takes the small number `0xd2` (with a sign that is -46) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 210 (in hex `0xd2`).
- **Registers:**  `rdx` was `0x10000` and is now `0xd2`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3008` (`Points+8`): `d2`. The lowest byte stands first. Reading does not change them.

#### Step 66 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x8                8                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xd2` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `8`. `inc` adds 1, and now it holds `9`.
- **Registers:**  `rbx` was `0x8` and is now `0x9`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `9`, with the number 16 (in hex `0x10`). Secretly it subtracts: 9 − 16 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a3009
0x7ff60e2a3009 <__data_start__+9>:    0xe6
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0x9                9                      r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xe6               230                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000d2
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a3009
0x7ff60e2a3009 <__data_start__+9>:    0xe6
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds `9`. It calculates `rax+rbx` and gets `0x7ff60e2a3009`. That is the place that we call `Points+9`. It takes the small number `0xe6` (with a sign that is -26) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 230 (in hex `0xe6`).
- **Registers:**  `rdx` was `0x10000` and is now `0xe6`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a3009` (`Points+9`): `e6`. The lowest byte stands first. Reading does not change them.

#### Step 73 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0x9                9                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xe6` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xa                10                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `9`. `inc` adds 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rbx` was `0x9` and is now `0xa`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xa                10                     r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 10 (in hex `0xa`), with the number 16 (in hex `0x10`). Secretly it subtracts: 10 − 16 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300a
0x7ff60e2a300a <__data_start__+10>:    0xfa
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xfa               250                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000e6
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300a
0x7ff60e2a300a <__data_start__+10>:    0xfa
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 10 (in hex `0xa`). It calculates `rax+rbx` and gets `0x7ff60e2a300a`. That is the place that we call `Points+10`. It takes the small number `0xfa` (with a sign that is -6) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 250 (in hex `0xfa`).
- **Registers:**  `rdx` was `0x10000` and is now `0xfa`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300a` (`Points+10`): `fa`. The lowest byte stands first. Reading does not change them.

#### Step 80 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xa                10                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xfa` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xb                11                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 10 (in hex `0xa`). `inc` adds 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rbx` was `0xa` and is now `0xb`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xb                11                     r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 11 (in hex `0xb`), with the number 16 (in hex `0x10`). Secretly it subtracts: 11 − 16 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xb                11                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xb                11                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xb                11                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300b
0x7ff60e2a300b <__data_start__+11>:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xb                11                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000fa
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300b
0x7ff60e2a300b <__data_start__+11>:    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 11 (in hex `0xb`). It calculates `rax+rbx` and gets `0x7ff60e2a300b`. That is the place that we call `Points+11`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rdx` was `0x10000` and is now `0xff`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300b` (`Points+11`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 87 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xb                11                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xc                12                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 11 (in hex `0xb`). `inc` adds 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rbx` was `0xb` and is now `0xc`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xc                12                     r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 12 (in hex `0xc`), with the number 16 (in hex `0x10`). Secretly it subtracts: 12 − 16 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xc                12                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xc                12                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xc                12                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300c
0x7ff60e2a300c <__data_start__+12>:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xc                12                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300c
0x7ff60e2a300c <__data_start__+12>:    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 12 (in hex `0xc`). It calculates `rax+rbx` and gets `0x7ff60e2a300c`. That is the place that we call `Points+12`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rdx` was `0x10000` and is now `0xff`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300c` (`Points+12`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 94 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xc                12                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xd                13                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 12 (in hex `0xc`). `inc` adds 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rbx` was `0xc` and is now `0xd`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xd                13                     r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 13 (in hex `0xd`), with the number 16 (in hex `0x10`). Secretly it subtracts: 13 − 16 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xd                13                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xd                13                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xd                13                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300d
0x7ff60e2a300d <__data_start__+13>:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xd                13                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300d
0x7ff60e2a300d <__data_start__+13>:    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 13 (in hex `0xd`). It calculates `rax+rbx` and gets `0x7ff60e2a300d`. That is the place that we call `Points+13`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rdx` was `0x10000` and is now `0xff`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300d` (`Points+13`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 101 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xd                13                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xe                14                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 13 (in hex `0xd`). `inc` adds 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rbx` was `0xd` and is now `0xe`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xe                14                     r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 14 (in hex `0xe`), with the number 16 (in hex `0x10`). Secretly it subtracts: 14 − 16 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xe                14                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xe                14                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xe                14                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300e
0x7ff60e2a300e <__data_start__+14>:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xe                14                     r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300e
0x7ff60e2a300e <__data_start__+14>:    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 14 (in hex `0xe`). It calculates `rax+rbx` and gets `0x7ff60e2a300e`. That is the place that we call `Points+14`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rdx` was `0x10000` and is now `0xff`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300e` (`Points+14`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 108 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xe                14                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 109 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0xf                15                     r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 14 (in hex `0xe`). `inc` adds 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rbx` was `0xe` and is now `0xf`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0xf                15                     r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 15 (in hex `0xf`), with the number 16 (in hex `0x10`). Secretly it subtracts: 15 − 16 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a146f     <main.main_Next>
  rbx 0xf                15                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a146f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 124, line 56: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x7ff60e2a146f <main.main_Next>:    lea    rax,[rip+0x1b8a]        # 0x7ff60e2a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1476     <main.main_Next+7>
  rbx 0xf                15                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3000` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x7ff60e2a3000`. `rip` was `0x7ff60e2a146f` and is now `0x7ff60e2a1476`. The instruction is 7 bytes long (`48 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 124, line 57: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1476 <main.main_Next+7>:    lea    rcx,[rip+0x1ba3]        # 0x7ff60e2a3020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a147d     <main.main_Next+14>
  rbx 0xf                15                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60e2a3020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff60e2a3020`. `rip` was `0x7ff60e2a1476` and is now `0x7ff60e2a147d`. The instruction is 7 bytes long (`48 8d 0d a3 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 124, line 58: `movzx edx, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x7ff60e2a147d <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff60e2a300f
0x7ff60e2a300f <__data_start__+15>:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff60e2a3000     140694776328192        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1481     <main.main_Next+18>
  rbx 0xf                15                     r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff60e2a3020     140694776328224        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0xff               255                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff60e2a300f
0x7ff60e2a300f <__data_start__+15>:    0xff
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff60e2a3000` and `rbx` holds 15 (in hex `0xf`). It calculates `rax+rbx` and gets `0x7ff60e2a300f`. That is the place that we call `Points+15`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rdx` was `0x10000` and is now `0xff`. `rip` was `0x7ff60e2a147d` and is now `0x7ff60e2a1481`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff60e2a300f` (`Points+15`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 115 of 124, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1481 <main.main_Next+18>:    call   0x7ff60e2a25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1486     <main.main_Next+23>
  rbx 0xf                15                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60e2a3000` and is now `0x4`. `rcx` was `0x7ff60e2a3020` and is now `0x5ffdb0`. `rdx` was `0xff` and is now `0x10000`. `rip` was `0x7ff60e2a1481` and is now `0x7ff60e2a1486`. The instruction is 5 bytes long (`e8 5a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 116 of 124, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1486 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1488     <main.main_Next+25>
* rbx 0x10               16                     r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 15 (in hex `0xf`). `inc` adds 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rbx` was `0xf` and is now `0x10`. `rip` was `0x7ff60e2a1486` and is now `0x7ff60e2a1488`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 124, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1488 <main.main_Next+25>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148b     <main.main_Next+28>
  rbx 0x10               16                     r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 16 (in hex `0x10`), with the number 16 (in hex `0x10`). Secretly it subtracts: 16 − 16 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff60e2a1488` and is now `0x7ff60e2a148b`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 124, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148b <main.main_Next+28>:    jl     0x7ff60e2a146f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a148d     <main.main_Next+30>
  rbx 0x10               16                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff60e2a148b` and is now `0x7ff60e2a148d`. The instruction is 2 bytes long (`7c e2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 124, line 63: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff60e2a148d <main.main_Next+30>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1492     <main.main_Next+35>
  rbx 0x10               16                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0xa`. `rip` was `0x7ff60e2a148d` and is now `0x7ff60e2a1492`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 124, line 64: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1492 <main.main_Next+35>:    call   0x7ff60e2a2770 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1497     <main.main_Pop_Regi…
  rbx 0x10               16                   * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xab10, 0x64, 0x0, 0x0}, v8_half = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xab10, 0x64, 0x0, 0x0}, v4_float = {0x15fe80b0, 0x7ffd, 0x64ab10, 0x0}, v2_double = {0x7ffd15fe80b0, 0x64ab10}, v16_int8 = {0xb0, 0x80, 0xfe, 0x15, 0xfd, 0x7f, 0x0, 0x0, 0x10, 0xab, 0x64, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xab10, 0x64, 0x0, 0x0}, v4_int32 = {0x15fe80b0, 0x7ffd, 0x64ab10, 0x0}, v2_int64 = {0x7ffd15fe80b0, 0x64ab10}, uint128 = 0x64ab1000007ffd15fe80b0}
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffe10`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa7d` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff60e2a1492` and is now `0x7ff60e2a1497`. The instruction is 5 bytes long (`e8 d9 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 121 of 124, line 66: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1497 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a1499     <main.main_Pop_Regi…
  rbx 0x10               16                     r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000ff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff60e2a1497` and is now `0x7ff60e2a1499`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 124, line 67: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff60e2a1499 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a149d     <main.main_Pop_Regi…
  rbx 0x10               16                     r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff60e2a7040    0x00007ff60e2a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60e2a14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff60e2a1499` and is now `0x7ff60e2a149d`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 123 of 124, line 68: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff60e2a149d <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a149e     <main.main_Pop_Regi…
* rbx 0x7ff60e2a7040     140694776344640        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff60e2a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff60e2a14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff60e2a7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x10` and is now `0x7ff60e2a7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff60e2a149d` and is now `0x7ff60e2a149e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 2a 0e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 124 of 124, line 69: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff60e2a149e <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60e2a10c9     <__tmainCRTStartup+…
  rbx 0x7ff60e2a7040     140694776344640        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x648630           6587952                es     0x2b               43
  rbp 0x7ff60e2a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6485c0           6587840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60e2a14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/36xb 0x7ff60e2a3000
0x7ff60e2a3000 <__data_start__>:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x7ff60e2a3008 <__data_start__+8>:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x7ff60e2a3010 <More>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3018 <More+8>:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x7ff60e2a3020 <Form>:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60e2a10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff60e2a149e` and is now `0x7ff60e2a10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 2a 0e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 73 to 84 of the 84 steps of `race`.** You find all of them in the extra book [44-sse.pdf](../textbook/steps/44-sse.pdf).

---

## More Programs

The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) shows the steps of the other programs of this chapter, too: `broken` (2), `dot` (12), `fixed` (11), `highest4` (15), `order` (12), `sparks` (264).

[Back to Week 62](WEEK062.md)
