# Week 60a: Every Line and Every Step in GDB

This is the second notebook of [Week 60](WEEK060.md), *Floating-Point Numbers: xmm Registers, Rounding and Converting*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 59a](../WEEK059/WEEK059a.md) has stopped. There you also find the source code of `divide`, and the way into `gdb`.

#### Step 9 of 23, line 66: `cvtss2sd xmm3, [Area]`

*load the product*

```text
(gdb) x/i $rip
=> 0x7ff71eb01486 <main+54>:    cvtss2sd xmm3,DWORD PTR [rip+0x5ba2]        # 0x7ff71eb07030 <Area>
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff71eb0148e     <main+62>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x402e0000, 0x0, 0x0}, v2_double = {0x402e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x402e0000, 0x0, 0x0}, v2_int64 = {0x402e000000000000, 0x0}, uint128 = 0x402e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07030`. It makes a double (8 bytes) from the float 15. The result is 15. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff71eb01486` and is now `0x7ff71eb0148e`. The instruction is 8 bytes long (`f3 0f 5a 1d a2 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb07030`: `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 10 of 23, line 67: `movq r9, xmm3`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff71eb0148e <main+62>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff71eb01493     <main+67>
  rbx 0x7ff71eb07050     140699348529232      * r9  0x402e000000000000 4624633867356078080    eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x402e0000, 0x0, 0x0}, v2_double = {0x402e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x402e0000, 0x0, 0x0}, v2_int64 = {0x402e000000000000, 0x0}, uint128 = 0x402e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x402e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x71b578` and is now `0x402e000000000000`. `rip` was `0x7ff71eb0148e` and is now `0x7ff71eb01493`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 23, line 68: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71eb01493 <main+67>:    lea    rcx,[rip+0x1b6e]        # 0x7ff71eb03008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff71eb0149a     <main+74>
  rbx 0x7ff71eb07050     140699348529232        r9  0x402e000000000000 4624633867356078080    eflags 0x206              [ PF IF ]
* rcx 0x7ff71eb03008     140699348512776        r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71eb03008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff71eb03008`. `rip` was `0x7ff71eb01493` and is now `0x7ff71eb0149a`. The instruction is 7 bytes long (`48 8d 0d 6e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 23, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff71eb0149a <main+74>:    call   0x7ff71eb02620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb0149f     <main+79>
  rbx 0x7ff71eb07050     140699348529232      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xc448, 0xf856, 0xc16f, 0x3e36, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc448, 0xf856, 0xc16f, 0x3e36, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf856c448, 0x3e36c16f, 0x0, 0x0}, v2_double = {0x3e36c16ff856c448, 0x0}, v16_int8 = {0x48, 0xc4, 0x56, 0xf8, 0x6f, 0xc1, 0x36, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc448, 0xf856, 0xc16f, 0x3e36, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf856c448, 0x3e36c16f, 0x0, 0x0}, v2_int64 = {0x3e36c16ff856c448, 0x0}, uint128 = 0x3e36c16ff856c448}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x5d38, 0xcd93, 0xe6df, 0x3e1d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d38, 0xcd93, 0xe6df, 0x3e1d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd935d38, 0x3e1de6df, 0x0, 0x0}, v2_double = {0x3e1de6dfcd935d38, 0x0}, v16_int8 = {0x38, 0x5d, 0x93, 0xcd, 0xdf, 0xe6, 0x1d, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d38, 0xcd93, 0xe6df, 0x3e1d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd935d38, 0x3e1de6df, 0x0, 0x0}, v2_int64 = {0x3e1de6dfcd935d38, 0x0}, uint128 = 0x3e1de6dfcd935d38}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff71eb07190` and is now `0x19`. `rcx` was `0x7ff71eb03008` and is now `0x5ffdb0`. `rdx` was `0x401e000000000000` and is now `0x10000`. `r8` was `0x4000000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x402e000000000000` and is now `0x2042`. `r10` was `0x9c3b0872b698` and is now `0x5ff880`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff71eb0149a` and is now `0x7ff71eb0149f`. The instruction is 5 bytes long (`e8 81 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 23, line 70: `sqrtss xmm0, [Area]`

*calculate the square root*

```text
(gdb) x/i $rip
=> 0x7ff71eb0149f <main+79>:    sqrtss xmm0,DWORD PTR [rip+0x5b89]        # 0x7ff71eb07030 <Area>
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014a7     <main+87>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4077def6, 0x0, 0x0, 0x0}, v2_double = {0x4077def6, 0x0}, v16_int8 = {0xf6, 0xde, 0x77, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4077def6, 0x0, 0x0, 0x0}, v2_int64 = {0x4077def6, 0x0}, uint128 = 0x4077def6}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07030`. It calculates the square root of 15. That is 3.872983, because 3.872983 × 3.872983 is about 15.
- **Registers:**  `rip` was `0x7ff71eb0149f` and is now `0x7ff71eb014a7`. The instruction is 8 bytes long (`f3 0f 51 05 89 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb07030`: `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 14 of 23, line 71: `movss [Root], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71eb014a7 <main+87>:    movss  DWORD PTR [rip+0x5b85],xmm0        # 0x7ff71eb07034 <Root>
(gdb) x/4xb 0x7ff71eb07034
0x7ff71eb07034 <Root>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014af     <main+95>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07034
0x7ff71eb07034 <Root>:    0xf6    0xde    0x77    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4077def6, 0x0, 0x0, 0x0}, v2_double = {0x4077def6, 0x0}, v16_int8 = {0xf6, 0xde, 0x77, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xdef6, 0x4077, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4077def6, 0x0, 0x0, 0x0}, v2_int64 = {0x4077def6, 0x0}, uint128 = 0x4077def6}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Root]`. The number is 3.872983.
- **Registers:**  `rip` was `0x7ff71eb014a7` and is now `0x7ff71eb014af`. The instruction is 8 bytes long (`f3 0f 11 05 85 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff71eb07034` were `00 00 00 00` and are now `f6 de 77 40`. The lowest byte stands first. As a float that is 3.872983.

#### Step 15 of 23, line 72: `cvtss2sd xmm1, [Area]`

*load the product*

```text
(gdb) x/i $rip
=> 0x7ff71eb014af <main+95>:    cvtss2sd xmm1,DWORD PTR [rip+0x5b79]        # 0x7ff71eb07030 <Area>
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014b7     <main+103>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x402e0000, 0x0, 0x0}, v2_double = {0x402e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x402e0000, 0x0, 0x0}, v2_int64 = {0x402e000000000000, 0x0}, uint128 = 0x402e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07030`. It makes a double (8 bytes) from the float 15. The result is 15. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff71eb014af` and is now `0x7ff71eb014b7`. The instruction is 8 bytes long (`f3 0f 5a 0d 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb07030`: `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 16 of 23, line 73: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff71eb014b7 <main+103>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014bc     <main+108>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x402e000000000000 4624633867356078080    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x402e0000, 0x0, 0x0}, v2_double = {0x402e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x402e0000, 0x0, 0x0}, v2_int64 = {0x402e000000000000, 0x0}, uint128 = 0x402e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x402e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x402e000000000000`. `rip` was `0x7ff71eb014b7` and is now `0x7ff71eb014bc`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 23, line 74: `cvtss2sd xmm2, [Root]`

*load the root*

```text
(gdb) x/i $rip
=> 0x7ff71eb014bc <main+108>:    cvtss2sd xmm2,DWORD PTR [rip+0x5b70]        # 0x7ff71eb07034 <Root>
(gdb) x/4xb 0x7ff71eb07034
0x7ff71eb07034 <Root>:    0xf6    0xde    0x77    0x40
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014c4     <main+116>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x402e000000000000 4624633867356078080    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07034
0x7ff71eb07034 <Root>:    0xf6    0xde    0x77    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x400efbde, 0x0, 0x0}, v2_double = {0x400efbdec0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0xde, 0xfb, 0xe, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x400efbde, 0x0, 0x0}, v2_int64 = {0x400efbdec0000000, 0x0}, uint128 = 0x400efbdec0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07034`. It makes a double (8 bytes) from the float 3.872983. The result is 3.872983456. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff71eb014bc` and is now `0x7ff71eb014c4`. The instruction is 8 bytes long (`f3 0f 5a 15 70 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb07034`: `f6 de 77 40`. The lowest byte stands first. Reading does not change them. As a float that is 3.872983.

#### Step 18 of 23, line 75: `movq r8, xmm2`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff71eb014c4 <main+116>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x19               25                   * r8  0x400efbdec0000000 4615903602223874048  * rip    0x7ff71eb014c9     <main+121>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x402e000000000000 4624633867356078080    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x400efbde, 0x0, 0x0}, v2_double = {0x400efbdec0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0xde, 0xfb, 0xe, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x400efbde, 0x0, 0x0}, v2_int64 = {0x400efbdec0000000, 0x0}, uint128 = 0x400efbdec0000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x400efbdec0000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x400efbdec0000000`. `rip` was `0x7ff71eb014c4` and is now `0x7ff71eb014c9`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 23, line 76: `lea rcx, [Text_Root]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71eb014c9 <main+121>:    lea    rcx,[rip+0x1b51]        # 0x7ff71eb03021 <Text_Root>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x400efbdec0000000 4615903602223874048  * rip    0x7ff71eb014d0     <main+128>
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff71eb03021     140699348512801        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x402e000000000000 4624633867356078080    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x401e000000000000
0x5ffe70:    0x4000000000000000    0x402e000000000000
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71eb03021` goes into `rcx`. This is the address of `Text_Root`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff71eb03021`. `rip` was `0x7ff71eb014c9` and is now `0x7ff71eb014d0`. The instruction is 7 bytes long (`48 8d 0d 51 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 23, line 77: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff71eb014d0 <main+128>:    call   0x7ff71eb02620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1c               28                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014d5     <main.main_Pop_Regi…
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x402e000000000000
0x5ffe70:    0x400efbdec0000000    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xec51, 0xeb22, 0xa17b, 0x3f2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec51, 0xeb22, 0xa17b, 0x3f2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xeb22ec51, 0x3f2da17b, 0x0, 0x0}, v2_double = {0x3f2da17beb22ec51, 0x0}, v16_int8 = {0x51, 0xec, 0x22, 0xeb, 0x7b, 0xa1, 0x2d, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xec51, 0xeb22, 0xa17b, 0x3f2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xeb22ec51, 0x3f2da17b, 0x0, 0x0}, v2_int64 = {0x3f2da17beb22ec51, 0x0}, uint128 = 0x3f2da17beb22ec51}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xd47, 0xd196, 0xa0ff, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd47, 0xd196, 0xa0ff, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd1960d47, 0xbf2da0ff, 0x0, 0x0}, v2_double = {0xbf2da0ffd1960d47, 0x0}, v16_int8 = {0x47, 0xd, 0x96, 0xd1, 0xff, 0xa0, 0x2d, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xd47, 0xd196, 0xa0ff, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd1960d47, 0xbf2da0ff, 0x0, 0x0}, v2_int64 = {0xbf2da0ffd1960d47, 0x0}, uint128 = 0xbf2da0ffd1960d47}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1c5d, 0xbb33, 0x1b4, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1c5d, 0xbb33, 0x1b4, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbb331c5d, 0x3fd001b4, 0x0, 0x0}, v2_double = {0x3fd001b4bb331c5d, 0x0}, v16_int8 = {0x5d, 0x1c, 0x33, 0xbb, 0xb4, 0x1, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1c5d, 0xbb33, 0x1b4, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbb331c5d, 0x3fd001b4, 0x0, 0x0}, v2_int64 = {0x3fd001b4bb331c5d, 0x0}, uint128 = 0x3fd001b4bb331c5d}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xfe56, 0xb6cc, 0xa4be, 0x3d34, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe56, 0xb6cc, 0xa4be, 0x3d34, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xb6ccfe56, 0x3d34a4be, 0x0, 0x0}, v2_double = {0x3d34a4beb6ccfe56, 0x0}, v16_int8 = {0x56, 0xfe, 0xcc, 0xb6, 0xbe, 0xa4, 0x34, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xfe56, 0xb6cc, 0xa4be, 0x3d34, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xb6ccfe56, 0x3d34a4be, 0x0, 0x0}, v2_int64 = {0x3d34a4beb6ccfe56, 0x0}, uint128 = 0x3d34a4beb6ccfe56}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xf4b8, 0xef52, 0xa176, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf4b8, 0xef52, 0xa176, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef52f4b8, 0xbf2da176, 0x0, 0x0}, v2_double = {0xbf2da176ef52f4b8, 0x0}, v16_int8 = {0xb8, 0xf4, 0x52, 0xef, 0x76, 0xa1, 0x2d, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf4b8, 0xef52, 0xa176, 0xbf2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef52f4b8, 0xbf2da176, 0x0, 0x0}, v2_int64 = {0xbf2da176ef52f4b8, 0x0}, uint128 = 0xbf2da176ef52f4b8}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x19` and is now `0x1c`. `rcx` was `0x7ff71eb03021` and is now `0x5ffdb0`. `rdx` was `0x402e000000000000` and is now `0x10000`. `r8` was `0x400efbdec0000000` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff71eb014d0` and is now `0x7ff71eb014d5`. The instruction is 5 bytes long (`e8 4b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 23, line 79: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff71eb014d5 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014d7     <main.main_Pop_Regi…
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x402e000000000000
0x5ffe70:    0x400efbdec0000000    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x7ff71eb014d5` and is now `0x7ff71eb014d7`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 23, line 80: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff71eb014d7 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb014db     <main.main_Pop_Regi…
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff71eb010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff71eb014e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff71eb014d7` and is now `0x7ff71eb014db`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 23, line 81: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff71eb014db <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71eb010c9     <__tmainCRTStartup+…
  rbx 0x7ff71eb07050     140699348529232        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff71eb014e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71eb010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff71eb014db` and is now `0x7ff71eb010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 b0 1e f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `tenth.asm`: the source code

```nasm
;
; FILE: tenth.asm
;
; DESCRIPTION:
; Adds one tenth ten times.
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
Tenth:
  dd        0.1                                                 ; one tenth, or nearly
One:
  dd        1.0                                                 ; exactly one
Text:
  db        "sum %.9f, equal to 1: %d", 10, 0                   ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop and compares with 1.
;
; @details The sum is not exactly 1.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       ecx, 10                                             ; ten times
.main_Next:
  addss     xmm0, [Tenth]                                       ; add one tenth
  dec       ecx                                                 ; one time less
  jnz       .main_Next                                          ; repeat for all
.main_Compare:
  xor       r8d, r8d                                            ; expect that they are different
  ucomiss   xmm0, [One]                                         ; compare with 1
  sete      r8b                                                 ; 1 if both are equal
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Tenth:`                               | A name for the memory that follows. In the code, `Tenth` is the address of its first byte, and `[Tenth]` is what lies there. |
| 24       | `dd 0.1`                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `One:`                                 | A name for the memory that follows. In the code, `One` is the address of its first byte, and `[One]` is what lies there. |
| 26       | `dd 1.0`                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "sum %.9f, equal to 1: %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                | The function `main` begins here. What it does: Adds in a loop and compares with 1. |
| 45       | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `xorps xmm0, xmm0`                     | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 48       | `mov ecx, 10`                          | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `.main_Next:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 50       | `addss xmm0, [Tenth]`                  | It adds the number in memory at the place that is called `Tenth` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 51       | `dec ecx`                              | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `jnz .main_Next`                       | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 53       | `.main_Compare:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 54       | `xor r8d, r8d`                         | It compares `r8d` with itself, bit by bit. Equal bits give 0, so `r8d` becomes 0. This is the short way to write 0 into a register. Writing to `r8d` sets the upper half of `r8` to 0. ZF becomes 1. |
| 55       | `ucomiss xmm0, [One]`                  | It compares the float in `xmm0` with the number in memory at the place that is called `One`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 56       | `sete r8b`                             | It writes 1 into `r8b` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 57       | `cvtss2sd xmm1, xmm0`                  | It makes a double from the float: it takes the number in `xmm0` and puts the result into `xmm1`. No flag changes. |
| 58       | `movq rdx, xmm1`                       | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 59       | `lea rcx, [Text]`                      | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 62       | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 64       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `tenth` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK060
PS> nasm -f win64 tenth.asm
PS> gcc tenth.obj -o tenth.exe
PS> gdb -q .\tenth.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff680461450 in main ()
(gdb) x/i $rip
=> 0x7ff680461450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 60 tenth
```

#### Step 1 of 43, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff680461450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461454     <main+4>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff680461450` and is now `0x7ff680461454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 43, line 47: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff680461454 <main+4>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461457     <main+7>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x7ff680461454` and is now `0x7ff680461457`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 43, line 48: `mov ecx, 10`

*ten times*

```text
(gdb) x/i $rip
=> 0x7ff680461457 <main+7>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0xa`. `rip` was `0x7ff680461457` and is now `0x7ff68046145c`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3dcccccd, 0x0, 0x0, 0x0}, v2_double = {0x3dcccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3dcccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3dcccccd, 0x0}, uint128 = 0x3dcccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0 + 0.1 = 0.1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 5 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
* rcx 0x9                9                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `rcx` was `0xa` and is now `0x9`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x9                9                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x9                9                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3e4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3e4ccccd, 0x0}, uint128 = 0x3e4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.1 + 0.1 = 0.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 8 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x202              [ IF ]
* rcx 0x8                8                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `rcx` was `0x9` and is now `0x8`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x8                8                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x8                8                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e99999a, 0x0, 0x0, 0x0}, v2_double = {0x3e99999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x99, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e99999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3e99999a, 0x0}, uint128 = 0x3e99999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.2 + 0.1 = 0.3. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 11 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
* rcx 0x7                7                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `rcx` was `0x8` and is now `0x7`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x7                7                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x7                7                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_double = {0x3ecccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3ecccccd, 0x0}, uint128 = 0x3ecccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.3 + 0.1 = 0.4. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 14 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `rcx` was `0x7` and is now `0x6`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x6                6                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.4 + 0.1 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 17 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x6` and is now `0x5`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f19999a, 0x0, 0x0, 0x0}, v2_double = {0x3f19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f19999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f19999a, 0x0}, uint128 = 0x3f19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.5 + 0.1 = 0.6. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 20 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x5` and is now `0x4`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x4                4                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x4                4                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f333334, 0x0, 0x0, 0x0}, v2_double = {0x3f333334, 0x0}, v16_int8 = {0x34, 0x33, 0x33, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f333334, 0x0, 0x0, 0x0}, v2_int64 = {0x3f333334, 0x0}, uint128 = 0x3f333334}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.6 + 0.1 = 0.7. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 23 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4cccce, 0x0, 0x0, 0x0}, v2_double = {0x3f4cccce, 0x0}, v16_int8 = {0xce, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4cccce, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4cccce, 0x0}, uint128 = 0x3f4cccce}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.7 + 0.1 = 0.8000001. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 26 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x3` and is now `0x2`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f666668, 0x0, 0x0, 0x0}, v2_double = {0x3f666668, 0x0}, v16_int8 = {0x68, 0x66, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f666668, 0x0, 0x0, 0x0}, v2_int64 = {0x3f666668, 0x0}, uint128 = 0x3f666668}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.8000001 + 0.1 = 0.9000001. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 29 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x2` and is now `0x1`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff68046145c     <main.main_Next>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff68046145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 43, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x7ff68046145c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x1b9c]        # 0x7ff680463000 <__data_start__>
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461464     <main.main_Next+8>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800001, 0x0, 0x0, 0x0}, v2_double = {0x3f800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800001, 0x0}, uint128 = 0x3f800001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463000`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.9000001 + 0.1 = 1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff68046145c` and is now `0x7ff680461464`. The instruction is 8 bytes long (`f3 0f 58 05 9c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463000` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 32 of 43, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x7ff680461464 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461466     <main.main_Next+10>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `ecx` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff680461464` and is now `0x7ff680461466`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 43, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff680461466 <main.main_Next+10>:    jne    0x7ff68046145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x6db8d0           7190736              * rip    0x7ff680461468     <main.main_Compare>
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff680461466` and is now `0x7ff680461468`. The instruction is 2 bytes long (`75 f4`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 43, line 54: `xor r8d, r8d`

*expect that they are different*

```text
(gdb) x/i $rip
=> 0x7ff680461468 <main.main_Compare>:    xor    r8d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576      * r8  0x0                0                    * rip    0x7ff68046146b     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r8d`. Before, it held 7190736 (in hex `0x6db8d0`).
- **Registers:**  `r8` was `0x6db8d0` and is now `0x0`. `rip` was `0x7ff680461468` and is now `0x7ff68046146b`. The instruction is 3 bytes long (`45 31 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 43, line 55: `ucomiss xmm0, [One]`

*compare with 1*

```text
(gdb) x/i $rip
=> 0x7ff68046146b <main.main_Compare+3>:    ucomiss xmm0,DWORD PTR [rip+0x1b92]        # 0x7ff680463004 <One>
(gdb) x/4xb 0x7ff680463004
0x7ff680463004 <One>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x0                0                    * rip    0x7ff680461472     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff680463004
0x7ff680463004 <One>:    0x00    0x00    0x80    0x3f
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800001, 0x0, 0x0, 0x0}, v2_double = {0x3f800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800001, 0x0}, uint128 = 0x3f800001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff680463004`. That is the place that we call `One`. It compares two floats: 1 and 1. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff68046146b` and is now `0x7ff680461472`. The instruction is 7 bytes long (`0f 2e 05 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff680463004` (`One`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 36 of 43, line 56: `sete r8b`

*1 if both are equal*

```text
(gdb) x/i $rip
=> 0x7ff680461472 <main.main_Compare+10>:    sete   r8b
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x0                0                    * rip    0x7ff680461476     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `r8b` becomes 0.
- **Registers:**  `rip` was `0x7ff680461472` and is now `0x7ff680461476`. The instruction is 4 bytes long (`41 0f 94 c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 43, line 57: `cvtss2sd xmm1, xmm0`

*make it a number with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff680461476 <main.main_Compare+14>:    cvtss2sd xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x0                0                    * rip    0x7ff68046147a     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x6d8630           7177776                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800001, 0x0, 0x0, 0x0}, v2_double = {0x3f800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800001, 0x0}, uint128 = 0x3f800001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x20000000, 0x3ff00000, 0x6275505c, 0x5c63696c}, v2_double = {0x3ff0000020000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x20, 0x0, 0x0, 0xf0, 0x3f, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x20000000, 0x3ff00000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x3ff0000020000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c3ff0000020000000}
```

- **What:** It makes a double (8 bytes) from the float 1. The result is 1.000000119. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff680461476` and is now `0x7ff68046147a`. The instruction is 4 bytes long (`f3 0f 5a c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 43, line 58: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff68046147a <main.main_Compare+18>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x0                0                    * rip    0x7ff68046147f     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x6f091a328a59     122084884908633        cs     0x33               51
* rdx 0x3ff0000020000000 4607182419336888320    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x20000000, 0x3ff00000, 0x6275505c, 0x5c63696c}, v2_double = {0x3ff0000020000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x20, 0x0, 0x0, 0xf0, 0x3f, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x20000000, 0x3ff00000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x3ff0000020000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c3ff0000020000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x3ff0000020000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x6d8630` and is now `0x3ff0000020000000`. `rip` was `0x7ff68046147a` and is now `0x7ff68046147f`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 43, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff68046147f <main.main_Compare+23>:    lea    rcx,[rip+0x1b82]        # 0x7ff680463008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff680467170     140696690782576        r8  0x0                0                    * rip    0x7ff680461486     <main.main_Compare+…
  rbx 0x7ff680467040     140696690782272        r9  0x6db568           7189864                eflags 0x202              [ IF ]
* rcx 0x7ff680463008     140696690765832        r10 0x6f091a328a59     122084884908633        cs     0x33               51
  rdx 0x3ff0000020000000 4607182419336888320    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff680467040
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff680463008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff680463008`. `rip` was `0x7ff68046147f` and is now `0x7ff680461486`. The instruction is 7 bytes long (`48 8d 0d 82 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 43, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff680461486 <main.main_Compare+30>:    call   0x7ff6804625e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1f               31                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68046148b     <main.main_Pop_Regi…
  rbx 0x7ff680467040     140696690782272      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x3ff0000020000000
0x5ffe70:    0x0000000000000000    0x00000000006db568
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb58d, 0xdaf0, 0xcb77, 0xbceb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb58d, 0xdaf0, 0xcb77, 0xbceb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xdaf0b58d, 0xbcebcb77, 0x0, 0x0}, v2_double = {0xbcebcb77daf0b58d, 0x0}, v16_int8 = {0x8d, 0xb5, 0xf0, 0xda, 0x77, 0xcb, 0xeb, 0xbc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb58d, 0xdaf0, 0xcb77, 0xbceb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xdaf0b58d, 0xbcebcb77, 0x0, 0x0}, v2_int64 = {0xbcebcb77daf0b58d, 0x0}, uint128 = 0xbcebcb77daf0b58d}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x380, 0x2000, 0xffff, 0x35df, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x380, 0x2000, 0xffff, 0x35df, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x20000380, 0x35dfffff, 0x0, 0x0}, v2_double = {0x35dfffff20000380, 0x0}, v16_int8 = {0x80, 0x3, 0x0, 0x20, 0xff, 0xff, 0xdf, 0x35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x380, 0x2000, 0xffff, 0x35df, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x20000380, 0x35dfffff, 0x0, 0x0}, v2_int64 = {0x35dfffff20000380, 0x0}, uint128 = 0x35dfffff20000380}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0xcb78, 0x3e6b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xcb78, 0x3e6b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3e6bcb78, 0x0, 0x0}, v2_double = {0x3e6bcb7800000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x78, 0xcb, 0x6b, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xcb78, 0x3e6b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3e6bcb78, 0x0, 0x0}, v2_int64 = {0x3e6bcb7800000000, 0x0}, uint128 = 0x3e6bcb7800000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xf685, 0x78f, 0xa937, 0xbbb8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf685, 0x78f, 0xa937, 0xbbb8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x78ff685, 0xbbb8a937, 0x0, 0x0}, v2_double = {0xbbb8a937078ff685, 0x0}, v16_int8 = {0x85, 0xf6, 0x8f, 0x7, 0x37, 0xa9, 0xb8, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf685, 0x78f, 0xa937, 0xbbb8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x78ff685, 0xbbb8a937, 0x0, 0x0}, v2_int64 = {0xbbb8a937078ff685, 0x0}, uint128 = 0xbbb8a937078ff685}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x5e75, 0x87f1, 0x4922, 0x3552, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e75, 0x87f1, 0x4922, 0x3552, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x87f15e75, 0x35524922, 0x0, 0x0}, v2_double = {0x3552492287f15e75, 0x0}, v16_int8 = {0x75, 0x5e, 0xf1, 0x87, 0x22, 0x49, 0x52, 0x35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5e75, 0x87f1, 0x4922, 0x3552, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x87f15e75, 0x35524922, 0x0, 0x0}, v2_int64 = {0x3552492287f15e75, 0x0}, uint128 = 0x3552492287f15e75}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 31 (in hex `0x1f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff680467170` and is now `0x1f`. `rcx` was `0x7ff680463008` and is now `0x5ffdb0`. `rdx` was `0x3ff0000020000000` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x6db568` and is now `0x2042`. `r10` was `0x6f091a328a59` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff680461486` and is now `0x7ff68046148b`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 43, line 62: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff68046148b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68046148d     <main.main_Pop_Regi…
  rbx 0x7ff680467040     140696690782272        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x3ff0000020000000
0x5ffe70:    0x0000000000000000    0x00000000006db568
0x5ffe80:    0x0000000000000001    0x00007ff6804610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 31 (in hex `0x1f`).
- **Registers:**  `rax` was `0x1f` and is now `0x0`. `rip` was `0x7ff68046148b` and is now `0x7ff68046148d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 43, line 63: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff68046148d <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff680461491     <main.main_Pop_Regi…
  rbx 0x7ff680467040     140696690782272        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6804610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6804614a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff68046148d` and is now `0x7ff680461491`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 43, line 64: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff680461491 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6804610c9     <__tmainCRTStartup+…
  rbx 0x7ff680467040     140696690782272        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8630           7177776                es     0x2b               43
  rbp 0x7ff680467048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d85c0           7177664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6804614a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/34xb 0x7ff680463000
0x7ff680463000 <__data_start__>:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x7ff680463008 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x7ff680463010 <Text+8>:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x7ff680463018 <Text+16>:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x7ff680463020 <Text+24>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6804610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff680461491` and is now `0x7ff6804610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 46 80 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `convert.asm`: the source code

```nasm
;
; FILE: convert.asm
;
; DESCRIPTION:
; From whole numbers to floats and back.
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
Points:
  dd        7                                                   ; a whole number
Half:
  dd        0.5                                                 ; one half
Text:
  db        "cut %d, rounded %d", 10, 0                         ; line for both ways

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves 7 and turns the result back in two ways.
;
; @details cvttss2si cuts, cvtss2si rounds.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cvtsi2ss  xmm0, dword [Points]                                ; 7 becomes 7.0
  mulss     xmm0, [Half]                                        ; 3.5
  cvttss2si edx, xmm0                                           ; cut the part behind the point
  cvtss2si  r8d, xmm0                                           ; round to the nearest number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                         | **What it does**                                             |
| -------- | -------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                  | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Points:`                        | A name for the memory that follows. In the code, `Points` is the address of its first byte, and `[Points]` is what lies there. |
| 24       | `dd 7`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Half:`                          | A name for the memory that follows. In the code, `Half` is the address of its first byte, and `[Half]` is what lies there. |
| 26       | `dd 0.5`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                          | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "cut %d, rounded %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                          | The function `main` begins here. What it does: Halves 7 and turns the result back in two ways. |
| 45       | `.main_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 40`                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `cvtsi2ss xmm0, dword [Points]`  | It makes a float from the whole number: it takes the number in memory at the place that is called `Points` and puts the result into `xmm0`. No flag changes. |
| 48       | `mulss xmm0, [Half]`             | It multiplies `xmm0` by the number in memory at the place that is called `Half`. These are floats. The result stays in `xmm0`. No flag changes. |
| 49       | `cvttss2si edx, xmm0`            | It makes a whole number from the float, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `edx`. No flag changes. |
| 50       | `cvtss2si r8d, xmm0`             | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `r8d`. No flag changes. |
| 51       | `lea rcx, [Text]`                | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `call printf`                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 53       | `.main_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 54       | `xor eax, eax`                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 55       | `add rsp, 40`                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 56       | `ret`                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `convert` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK060
PS> nasm -f win64 convert.asm
PS> gcc convert.obj -o convert.exe
PS> gdb -q .\convert.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff649861450 in main ()
(gdb) x/i $rip
=> 0x7ff649861450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 60 convert
```

#### Step 1 of 10, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff649861450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000        r8  0x7ab8f0           8042736              * rip    0x7ff649861454     <main+4>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
  rdx 0x7a8640           8029760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff649861450` and is now `0x7ff649861454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 10, line 47: `cvtsi2ss xmm0, dword [Points]`

*7 becomes 7.0*

```text
(gdb) x/i $rip
=> 0x7ff649861454 <main+4>:    cvtsi2ss xmm0,DWORD PTR [rip+0x1ba4]        # 0x7ff649863000 <__data_start__>
(gdb) x/4xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000        r8  0x7ab8f0           8042736              * rip    0x7ff64986145c     <main+12>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
  rdx 0x7a8640           8029760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40e00000, 0x0, 0x0, 0x0}, v2_double = {0x40e00000, 0x0}, v16_int8 = {0x0, 0x0, 0xe0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40e00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40e00000, 0x0}, uint128 = 0x40e00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff649863000`. That is the place that we call `Points`. It makes a float from the whole number 7. The result 7 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff649861454` and is now `0x7ff64986145c`. The instruction is 8 bytes long (`f3 0f 2a 05 a4 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff649863000` (`Points`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 3 of 10, line 48: `mulss xmm0, [Half]`

*3.5*

```text
(gdb) x/i $rip
=> 0x7ff64986145c <main+12>:    mulss  xmm0,DWORD PTR [rip+0x1ba0]        # 0x7ff649863004 <Half>
(gdb) x/4xb 0x7ff649863004
0x7ff649863004 <Half>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000        r8  0x7ab8f0           8042736              * rip    0x7ff649861464     <main+20>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
  rdx 0x7a8640           8029760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff649863004
0x7ff649863004 <Half>:    0x00    0x00    0x00    0x3f
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff649863004`. That is the place that we call `Half`. It calculates with the lowest float of each register: 7 × 0.5 = 3.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff64986145c` and is now `0x7ff649861464`. The instruction is 8 bytes long (`f3 0f 59 05 a0 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff649863004` (`Half`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 4 of 10, line 49: `cvttss2si edx, xmm0`

*cut the part behind the point*

```text
(gdb) x/i $rip
=> 0x7ff649861464 <main+20>:    cvttss2si edx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000        r8  0x7ab8f0           8042736              * rip    0x7ff649861468     <main+24>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** It makes a whole number from the float 3.5. Everything behind the point is cut off, and `edx` becomes 3.
- **Registers:**  `rdx` was `0x7a8640` and is now `0x3`. `rip` was `0x7ff649861464` and is now `0x7ff649861468`. The instruction is 4 bytes long (`f3 0f 2c d0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 10, line 50: `cvtss2si r8d, xmm0`

*round to the nearest number*

```text
(gdb) x/i $rip
=> 0x7ff649861468 <main+24>:    cvtss2si r8d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000      * r8  0x4                4                    * rip    0x7ff64986146d     <main+29>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** It makes a whole number from the float 3.5. It rounds to the nearest whole number, and `r8d` becomes 4.
- **Registers:**  `r8` was `0x7ab8f0` and is now `0x4`. `rip` was `0x7ff649861468` and is now `0x7ff64986146d`. The instruction is 5 bytes long (`f3 44 0f 2d c0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 10, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff64986146d <main+29>:    lea    rcx,[rip+0x1b94]        # 0x7ff649863008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff649867170     140695772230000        r8  0x4                4                    * rip    0x7ff649861474     <main+36>
  rbx 0x7ff649867040     140695772229696        r9  0x7ab578           8041848                eflags 0x206              [ PF IF ]
* rcx 0x7ff649863008     140695772213256        r10 0x7c6d561f53a3     136809038173091        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff649867040
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff649863008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff649863008`. `rip` was `0x7ff64986146d` and is now `0x7ff649861474`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 10, line 52: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff649861474 <main+36>:    call   0x7ff6498625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff649861479     <main.main_Pop_Regi…
  rbx 0x7ff649867040     140695772229696      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x00000000007ab578
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff649867170` and is now `0x11`. `rcx` was `0x7ff649863008` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x4` and is now `0x7ffffffffffffffc`. `r9` was `0x7ab578` and is now `0x2042`. `r10` was `0x7c6d561f53a3` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff649861474` and is now `0x7ff649861479`. The instruction is 5 bytes long (`e8 47 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 10, line 54: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff649861479 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64986147b     <main.main_Pop_Regi…
  rbx 0x7ff649867040     140695772229696        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000004    0x00000000007ab578
0x5ffe80:    0x0000000000000001    0x00007ff6498610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x11` and is now `0x0`. `rip` was `0x7ff649861479` and is now `0x7ff64986147b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 10, line 55: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64986147b <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64986147f     <main.main_Pop_Regi…
  rbx 0x7ff649867040     140695772229696        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6498610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff649861480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff64986147b` and is now `0x7ff64986147f`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 10 of 10, line 56: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff64986147f <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6498610c9     <__tmainCRTStartup+…
  rbx 0x7ff649867040     140695772229696        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x7a8640           8029760                es     0x2b               43
  rbp 0x7ff649867048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7a85d0           8029648                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff649861480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff649863000
0x7ff649863000 <__data_start__>:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x7ff649863008 <Text>:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x7ff649863010 <Text+8>:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x7ff649863018 <Text+16>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6498610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff64986147f` and is now `0x7ff6498610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 86 49 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 9 to 23 of the 23 steps of `divide`.** You find all of them in the extra book [43-floats.pdf](../textbook/steps/43-floats.pdf).

---

## More Programs

The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) shows the steps of the other programs of this chapter, too: `average` (29), `broken` (10), `fall` (108), `far` (20), `fixed` (11), `order` (11).

[Back to Week 60](WEEK060.md)
