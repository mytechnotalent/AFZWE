# Week 91a: Every Line and Every Step in GDB

This is the second notebook of [Week 91](WEEK091.md), *Things: Eight Sides, Solid Bodies and New Things*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 90a](../WEEK090/WEEK090a.md) has stopped. There you also find the source code of `things`, and the way into `gdb`.

#### Step 74 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff70692154c <main.main_Doors+30>:    call   0x7ff70692268d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921551     <main.main_Doors+35>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
* rdx 0x7ff706cab048     140698947596360      * r11 0x7ff706ca63f0     140698947576816        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff706cab048`. `r11` was `0x0` and is now `0x7ff706ca63f0`. `rip` was `0x7ff70692154c` and is now `0x7ff706921551`. The instruction is 5 bytes long (`e8 3c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff706921551 <main.main_Doors+35>:    call   0x7ff706924247 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921556     <main.main_Doors+40>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
  rdx 0x7ff706cab048     140698947596360      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff706ca63f0` and is now `0x3f800000`. `rip` was `0x7ff706921551` and is now `0x7ff706921556`. The instruction is 5 bytes long (`e8 f1 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff706921556 <main.main_Doors+40>:    call   0x7ff706922d59 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9c1920          178002208            * rip    0x7ff70692155b     <main.main_Doors+45>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95356f0          156456688            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_double = {0x3f708fee3f708fee, 0x0}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_int64 = {0x3f708fee3f708fee, 0x0}, uint128 = 0x3f708fee3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff706cab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff706cab048` and is now `0x95356f0`. `r8` was `0x95b98b0` and is now `0xa9c1920`. `r9` was `0x95b98b0` and is now `0x1405`. `r10` was `0x9640000` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff706921556` and is now `0x7ff70692155b`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff70692155b <main.main_Doors+45>:    call   0x7ff7069249ce <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x95259c0          156391872            * rip    0x7ff706921560     <main.main_Doors+50>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9528310          156402448              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9528310`. `rdx` was `0x95356f0` and is now `0x5ffe28`. `r8` was `0xa9c1920` and is now `0x95259c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff70692155b` and is now `0x7ff706921560`. The instruction is 5 bytes long (`e8 6e 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff706921560 <main.main_Doors+50>:    call   0x7ff706923874 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff706921565     <main.main_Doors+55>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x692b10           6892304              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xedcb, 0x3503, 0x3221, 0x3ff3, 0xedcb, 0x3503, 0x3221, 0x3ff3}, v8_half = {0xedcb, 0x3503, 0x3221, 0x3ff3, 0xedcb, 0x3503, 0x3221, 0x3ff3}, v4_float = {0x3503edcb, 0x3ff33221, 0x3503edcb, 0x3ff33221}, v2_double = {0x3ff332213503edcb, 0x3ff332213503edcb}, v16_int8 = {0xcb, 0xed, 0x3, 0x35, 0x21, 0x32, 0xf3, 0x3f, 0xcb, 0xed, 0x3, 0x35, 0x21, 0x32, 0xf3, 0x3f}, v8_int16 = {0xedcb, 0x3503, 0x3221, 0x3ff3, 0xedcb, 0x3503, 0x3221, 0x3ff3}, v4_int32 = {0x3503edcb, 0x3ff33221, 0x3503edcb, 0x3ff33221}, v2_int64 = {0x3ff332213503edcb, 0x3ff332213503edcb}, uint128 = 0x3ff332213503edcb3ff332213503edcb}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb4b0, 0xf786, 0x9ec1, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb4b0, 0xf786, 0x9ec1, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf786b4b0, 0x3fb79ec1, 0x0, 0x0}, v2_double = {0x3fb79ec1f786b4b0, 0x0}, v16_int8 = {0xb0, 0xb4, 0x86, 0xf7, 0xc1, 0x9e, 0xb7, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb4b0, 0xf786, 0x9ec1, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf786b4b0, 0x3fb79ec1, 0x0, 0x0}, v2_int64 = {0x3fb79ec1f786b4b0, 0x0}, uint128 = 0x3fb79ec1f786b4b0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9528310` and is now `0x692b10`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x95259c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x30e800`. `rip` was `0x7ff706921560` and is now `0x7ff706921565`. The instruction is 5 bytes long (`e8 0f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff706921565 <main.main_Doors+55>:    jmp    0x7ff7069214dc <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7069214dc     <main.main_Next>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x692b10           6892304                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff706921565` and is now `0x7ff7069214dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7069214dc <main.main_Next>:    call   0x7ff706923835 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e1     <main.main_Next+5>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x692b10` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x30e800` and is now `0x246`. `rip` was `0x7ff7069214dc` and is now `0x7ff7069214e1`. The instruction is 5 bytes long (`e8 54 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e1 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e3     <main.main_Next+7>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7069214e1` and is now `0x7ff7069214e3`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7069214e3 <main.main_Next+7>:    je     0x7ff70692156a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e9     <main.main_Next+13>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7069214e3` and is now `0x7ff7069214e9`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e9 <main.main_Next+13>:    call   0x7ff70692359b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214ee     <main.main_Next+18>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x109              265                  * r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff706a3b07c`. `r11` was `0x246` and is now `0x3`. `rip` was `0x7ff7069214e9` and is now `0x7ff7069214ee`. The instruction is 5 bytes long (`e8 ad 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 84 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7069214ee <main.main_Next+18>:    call   0x7ff706923665 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214f3     <main.main_Next+23>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7069214ee` and is now `0x7ff7069214f3`. The instruction is 5 bytes long (`e8 72 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 844, line 118: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7069214f3 <main.main_Next+23>:    lea    rcx,[rip+0x11ceba]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214fa     <main.main_Next+30>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff706a3e3b4`. `rip` was `0x7ff7069214f3` and is now `0x7ff7069214fa`. The instruction is 7 bytes long (`48 8d 0d ba ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff7069214fa <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317aea]        # 0x7ff706c38fec <Move_X>
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921502     <main.main_Next+38>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7069214fa` and is now `0x7ff706921502`. The instruction is 8 bytes long (`f3 0f 10 05 ea 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 87 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff706921502 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317ae6]        # 0x7ff706c38ff0 <Move_Y>
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150a     <main.main_Next+46>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff706921502` and is now `0x7ff70692150a`. The instruction is 8 bytes long (`f3 0f 10 0d e6 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 88 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff70692150a <main.main_Next+46>:    call   0x7ff706923b3a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150f     <main.main_Next+51>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620      * r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff706a3b07c` and is now `0xa9d7d20`. `rip` was `0x7ff70692150a` and is now `0x7ff70692150f`. The instruction is 5 bytes long (`e8 2b 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 844, line 122: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff70692150f <main.main_Next+51>:    lea    rcx,[rip+0x11ce9e]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921516     <main.main_Next+58>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff70692150f` and is now `0x7ff706921516`. The instruction is 7 bytes long (`48 8d 0d 9e ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff706921516 <main.main_Next+58>:    call   0x7ff706923ba7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692151b     <main.main_Next+63>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff706921516` and is now `0x7ff70692151b`. The instruction is 5 bytes long (`e8 8c 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 844, line 124: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff70692151b <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921520     <main.main_Next+68>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x6a3e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff706a3e3b4` and is now `0x45`. `rip` was `0x7ff70692151b` and is now `0x7ff706921520`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 844, line 125: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff706921520 <main.main_Next+68>:    call   0x7ff706921674 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921525     <main.main_Next+73>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9d7d20` and is now `0x7ff706a3b07c`. `rip` was `0x7ff706921520` and is now `0x7ff706921525`. The instruction is 5 bytes long (`e8 4f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff706921525 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921527     <main.main_Next+75>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff706921525` and is now `0x7ff706921527`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff706921527 <main.main_Next+75>:    je     0x7ff70692152e <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692152e     <main.main_Doors>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff706921527` and is now `0x7ff70692152e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff70692152e <main.main_Doors>:    call   0x7ff706921c27 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921533     <main.main_Doors+5>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff70692152e` and is now `0x7ff706921533`. The instruction is 5 bytes long (`e8 f4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff706921533 <main.main_Doors+5>:    call   0x7ff706924337 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921538     <main.main_Doors+10>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x7ff706c39790     140698947131280      * r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e800001, 0x0, 0x0, 0x0}, v2_double = {0x3e800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3e800001, 0x0}, uint128 = 0x3e800001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x7ff706c39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff706a3b07c` and is now `0x7ff706a3e64c`. `rip` was `0x7ff706921533` and is now `0x7ff706921538`. The instruction is 5 bytes long (`e8 ff 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 844, line 132: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff706921538 <main.main_Doors+10>:    call   0x7ff70692375f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692153d     <main.main_Doors+15>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff706c39790     140698947131280        r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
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

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff706921538` and is now `0x7ff70692153d`. The instruction is 5 bytes long (`e8 22 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 844, line 133: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff70692153d <main.main_Doors+15>:    call   0x7ff706924982 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x95259c0          156391872            * rip    0x7ff706921542     <main.main_Doors+20>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9525a80          156392064              r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x0, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x0, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff706c39790` and is now `0x9525a80`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x95259c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x3` and is now `0x0`. `rip` was `0x7ff70692153d` and is now `0x7ff706921542`. The instruction is 5 bytes long (`e8 40 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 844, line 134: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff706921542 <main.main_Doors+20>:    call   0x7ff706922d44 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9c1920          178002208            * rip    0x7ff706921547     <main.main_Doors+25>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0xaa1dc40          178379840              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x9525a80` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa1dc40`. `r8` was `0x95259c0` and is now `0xa9c1920`. `rip` was `0x7ff706921542` and is now `0x7ff706921547`. The instruction is 5 bytes long (`e8 fd 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 844, line 135: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff706921547 <main.main_Doors+25>:    call   0x7ff706925047 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff706cab048     140698947596360      * r8  0x95b98b0          156997808            * rip    0x7ff70692154c     <main.main_Doors+30>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x95b98b0          156997808            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9640000          157548544              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff706cab048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa1dc40` and is now `0x0`. `r8` was `0xa9c1920` and is now `0x95b98b0`. `r9` was `0x0` and is now `0x95b98b0`. `r10` was `0x7ff706a3e64c` and is now `0x9640000`. `rip` was `0x7ff706921547` and is now `0x7ff70692154c`. The instruction is 5 bytes long (`e8 fb 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff70692154c <main.main_Doors+30>:    call   0x7ff70692268d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921551     <main.main_Doors+35>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
* rdx 0x7ff706cab048     140698947596360      * r11 0x7ff706ca63f0     140698947576816        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff706cab048`. `r11` was `0x0` and is now `0x7ff706ca63f0`. `rip` was `0x7ff70692154c` and is now `0x7ff706921551`. The instruction is 5 bytes long (`e8 3c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff706921551 <main.main_Doors+35>:    call   0x7ff706924247 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921556     <main.main_Doors+40>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
  rdx 0x7ff706cab048     140698947596360      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff706ca63f0` and is now `0x3f800000`. `rip` was `0x7ff706921551` and is now `0x7ff706921556`. The instruction is 5 bytes long (`e8 f1 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff706921556 <main.main_Doors+40>:    call   0x7ff706922d59 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9c1920          178002208            * rip    0x7ff70692155b     <main.main_Doors+45>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95356f0          156456688            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_double = {0x3f708fee3f708fee, 0x0}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_int64 = {0x3f708fee3f708fee, 0x0}, uint128 = 0x3f708fee3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff706cab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff706cab048` and is now `0x95356f0`. `r8` was `0x95b98b0` and is now `0xa9c1920`. `r9` was `0x95b98b0` and is now `0x1405`. `r10` was `0x9640000` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff706921556` and is now `0x7ff70692155b`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff70692155b <main.main_Doors+45>:    call   0x7ff7069249ce <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x951b1c0          156348864            * rip    0x7ff706921560     <main.main_Doors+50>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x951db10          156359440              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x951db10`. `rdx` was `0x95356f0` and is now `0x5ffe28`. `r8` was `0xa9c1920` and is now `0x951b1c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff70692155b` and is now `0x7ff706921560`. The instruction is 5 bytes long (`e8 6e 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff706921560 <main.main_Doors+50>:    call   0x7ff706923874 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff706921565     <main.main_Doors+55>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x692b10           6892304              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x832, 0xd607, 0xb5cc, 0x3ff4, 0x832, 0xd607, 0xb5cc, 0x3ff4}, v8_half = {0x832, 0xd607, 0xb5cc, 0x3ff4, 0x832, 0xd607, 0xb5cc, 0x3ff4}, v4_float = {0xd6070832, 0x3ff4b5cc, 0xd6070832, 0x3ff4b5cc}, v2_double = {0x3ff4b5ccd6070832, 0x3ff4b5ccd6070832}, v16_int8 = {0x32, 0x8, 0x7, 0xd6, 0xcc, 0xb5, 0xf4, 0x3f, 0x32, 0x8, 0x7, 0xd6, 0xcc, 0xb5, 0xf4, 0x3f}, v8_int16 = {0x832, 0xd607, 0xb5cc, 0x3ff4, 0x832, 0xd607, 0xb5cc, 0x3ff4}, v4_int32 = {0xd6070832, 0x3ff4b5cc, 0xd6070832, 0x3ff4b5cc}, v2_int64 = {0x3ff4b5ccd6070832, 0x3ff4b5ccd6070832}, uint128 = 0x3ff4b5ccd60708323ff4b5ccd6070832}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xa670, 0x1031, 0x3aba, 0x3fb8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa670, 0x1031, 0x3aba, 0x3fb8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1031a670, 0x3fb83aba, 0x0, 0x0}, v2_double = {0x3fb83aba1031a670, 0x0}, v16_int8 = {0x70, 0xa6, 0x31, 0x10, 0xba, 0x3a, 0xb8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa670, 0x1031, 0x3aba, 0x3fb8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1031a670, 0x3fb83aba, 0x0, 0x0}, v2_int64 = {0x3fb83aba1031a670, 0x0}, uint128 = 0x3fb83aba1031a670}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x951db10` and is now `0x692b10`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x951b1c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x30e800`. `rip` was `0x7ff706921560` and is now `0x7ff706921565`. The instruction is 5 bytes long (`e8 0f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff706921565 <main.main_Doors+55>:    jmp    0x7ff7069214dc <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7069214dc     <main.main_Next>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x692b10           6892304                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff706921565` and is now `0x7ff7069214dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7069214dc <main.main_Next>:    call   0x7ff706923835 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e1     <main.main_Next+5>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x692b10` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x30e800` and is now `0x246`. `rip` was `0x7ff7069214dc` and is now `0x7ff7069214e1`. The instruction is 5 bytes long (`e8 54 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e1 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e3     <main.main_Next+7>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7069214e1` and is now `0x7ff7069214e3`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7069214e3 <main.main_Next+7>:    je     0x7ff70692156a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e9     <main.main_Next+13>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7069214e3` and is now `0x7ff7069214e9`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e9 <main.main_Next+13>:    call   0x7ff70692359b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214ee     <main.main_Next+18>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x109              265                  * r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff706a3b07c`. `r11` was `0x246` and is now `0x4`. `rip` was `0x7ff7069214e9` and is now `0x7ff7069214ee`. The instruction is 5 bytes long (`e8 ad 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7069214ee <main.main_Next+18>:    call   0x7ff706923665 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214f3     <main.main_Next+23>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7069214ee` and is now `0x7ff7069214f3`. The instruction is 5 bytes long (`e8 72 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 112 of 844, line 118: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7069214f3 <main.main_Next+23>:    lea    rcx,[rip+0x11ceba]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214fa     <main.main_Next+30>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff706a3e3b4`. `rip` was `0x7ff7069214f3` and is now `0x7ff7069214fa`. The instruction is 7 bytes long (`48 8d 0d ba ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff7069214fa <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317aea]        # 0x7ff706c38fec <Move_X>
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921502     <main.main_Next+38>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7069214fa` and is now `0x7ff706921502`. The instruction is 8 bytes long (`f3 0f 10 05 ea 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 114 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff706921502 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317ae6]        # 0x7ff706c38ff0 <Move_Y>
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150a     <main.main_Next+46>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff706921502` and is now `0x7ff70692150a`. The instruction is 8 bytes long (`f3 0f 10 0d e6 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 115 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff70692150a <main.main_Next+46>:    call   0x7ff706923b3a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150f     <main.main_Next+51>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620      * r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff706a3b07c` and is now `0xa9d7d20`. `rip` was `0x7ff70692150a` and is now `0x7ff70692150f`. The instruction is 5 bytes long (`e8 2b 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 116 of 844, line 122: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff70692150f <main.main_Next+51>:    lea    rcx,[rip+0x11ce9e]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921516     <main.main_Next+58>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff70692150f` and is now `0x7ff706921516`. The instruction is 7 bytes long (`48 8d 0d 9e ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff706921516 <main.main_Next+58>:    call   0x7ff706923ba7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692151b     <main.main_Next+63>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff706921516` and is now `0x7ff70692151b`. The instruction is 5 bytes long (`e8 8c 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 118 of 844, line 124: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff70692151b <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921520     <main.main_Next+68>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x6a3e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff706a3e3b4` and is now `0x45`. `rip` was `0x7ff70692151b` and is now `0x7ff706921520`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 844, line 125: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff706921520 <main.main_Next+68>:    call   0x7ff706921674 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921525     <main.main_Next+73>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9d7d20` and is now `0x7ff706a3b07c`. `rip` was `0x7ff706921520` and is now `0x7ff706921525`. The instruction is 5 bytes long (`e8 4f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff706921525 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921527     <main.main_Next+75>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff706921525` and is now `0x7ff706921527`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff706921527 <main.main_Next+75>:    je     0x7ff70692152e <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692152e     <main.main_Doors>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff706921527` and is now `0x7ff70692152e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff70692152e <main.main_Doors>:    call   0x7ff706921c27 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921533     <main.main_Doors+5>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff70692152e` and is now `0x7ff706921533`. The instruction is 5 bytes long (`e8 f4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff706921533 <main.main_Doors+5>:    call   0x7ff706924337 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921538     <main.main_Doors+10>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x7ff706c39790     140698947131280      * r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3eaaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaaaaab, 0x0}, uint128 = 0x3eaaaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x7ff706c39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff706a3b07c` and is now `0x7ff706a3e64c`. `rip` was `0x7ff706921533` and is now `0x7ff706921538`. The instruction is 5 bytes long (`e8 ff 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 124 of 844, line 132: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff706921538 <main.main_Doors+10>:    call   0x7ff70692375f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692153d     <main.main_Doors+15>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff706c39790     140698947131280        r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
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

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff706921538` and is now `0x7ff70692153d`. The instruction is 5 bytes long (`e8 22 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 125 of 844, line 133: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff70692153d <main.main_Doors+15>:    call   0x7ff706924982 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x951b1c0          156348864            * rip    0x7ff706921542     <main.main_Doors+20>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x951b280          156349056              r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_double = {0x0, 0xc18888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_int64 = {0x0, 0xc18888a93fccccfd}, uint128 = 0xc18888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x29, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc429}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4298ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4298ad200000000}, uint128 = 0xc4298ad2000000003eaf1d6c3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v8_half = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_float = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_double = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0xd2, 0x8a, 0x27, 0xc4}, v8_int16 = {0x8fee, 0x3f70, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x8ad2, 0xc427}, v4_int32 = {0x3f708fee, 0x3eaf1d6c, 0x0, 0xc4278ad2}, v2_int64 = {0x3eaf1d6c3f708fee, 0xc4278ad200000000}, uint128 = 0xc4278ad2000000003eaf1d6c3f708fee}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff706c39790` and is now `0x951b280`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x951b1c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x4` and is now `0x0`. `rip` was `0x7ff70692153d` and is now `0x7ff706921542`. The instruction is 5 bytes long (`e8 40 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 844, line 134: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff706921542 <main.main_Doors+20>:    call   0x7ff706922d44 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9c1920          178002208            * rip    0x7ff706921547     <main.main_Doors+25>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0xaa1dc40          178379840              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x951b280` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa1dc40`. `r8` was `0x951b1c0` and is now `0xa9c1920`. `rip` was `0x7ff706921542` and is now `0x7ff706921547`. The instruction is 5 bytes long (`e8 fd 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 127 of 844, line 135: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff706921547 <main.main_Doors+25>:    call   0x7ff706925047 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff706cab048     140698947596360      * r8  0x95b98b0          156997808            * rip    0x7ff70692154c     <main.main_Doors+30>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x95b98b0          156997808            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9640000          157548544              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff706cab048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa1dc40` and is now `0x0`. `r8` was `0xa9c1920` and is now `0x95b98b0`. `r9` was `0x0` and is now `0x95b98b0`. `r10` was `0x7ff706a3e64c` and is now `0x9640000`. `rip` was `0x7ff706921547` and is now `0x7ff70692154c`. The instruction is 5 bytes long (`e8 fb 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 128 of 844, line 136: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff70692154c <main.main_Doors+30>:    call   0x7ff70692268d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921551     <main.main_Doors+35>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
* rdx 0x7ff706cab048     140698947596360      * r11 0x7ff706ca63f0     140698947576816        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff706cab048`. `r11` was `0x0` and is now `0x7ff706ca63f0`. `rip` was `0x7ff70692154c` and is now `0x7ff706921551`. The instruction is 5 bytes long (`e8 3c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 129 of 844, line 137: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff706921551 <main.main_Doors+35>:    call   0x7ff706924247 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff706cab048     140698947596360        r8  0x95b98b0          156997808            * rip    0x7ff706921556     <main.main_Doors+40>
  rbx 0x7ff706cb3490     140698947630224        r9  0x95b98b0          156997808              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9640000          157548544              cs     0x33               51
  rdx 0x7ff706cab048     140698947596360      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_double = {0x4475e2bd, 0x0}, v16_int8 = {0xbd, 0xe2, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xe2bd, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475e2bd, 0x0, 0x0, 0x0}, v2_int64 = {0x4475e2bd, 0x0}, uint128 = 0x4475e2bd}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42638b62, 0x0, 0x0, 0x0}, v2_double = {0x42638b62, 0x0}, v16_int8 = {0x62, 0x8b, 0x63, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x8b62, 0x4263, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42638b62, 0x0, 0x0, 0x0}, v2_int64 = {0x42638b62, 0x0}, uint128 = 0x42638b62}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff706ca63f0` and is now `0x3f800000`. `rip` was `0x7ff706921551` and is now `0x7ff706921556`. The instruction is 5 bytes long (`e8 f1 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 130 of 844, line 138: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff706921556 <main.main_Doors+40>:    call   0x7ff706922d59 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9c1920          178002208            * rip    0x7ff70692155b     <main.main_Doors+45>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95356f0          156456688            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_double = {0x3f708fee3f708fee, 0x0}, v16_int8 = {0xee, 0x8f, 0x70, 0x3f, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8fee, 0x3f70, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fee, 0x3f708fee, 0x0, 0x0}, v2_int64 = {0x3f708fee3f708fee, 0x0}, uint128 = 0x3f708fee3f708fee}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff706cab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff706cab048` and is now `0x95356f0`. `r8` was `0x95b98b0` and is now `0xa9c1920`. `r9` was `0x95b98b0` and is now `0x1405`. `r10` was `0x9640000` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff706921556` and is now `0x7ff70692155b`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 844, line 139: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff70692155b <main.main_Doors+45>:    call   0x7ff7069249ce <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x95259c0          156391872            * rip    0x7ff706921560     <main.main_Doors+50>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9528310          156402448              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9528310`. `rdx` was `0x95356f0` and is now `0x5ffe28`. `r8` was `0xa9c1920` and is now `0x95259c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff70692155b` and is now `0x7ff706921560`. The instruction is 5 bytes long (`e8 6e 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 132 of 844, line 140: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff706921560 <main.main_Doors+50>:    call   0x7ff706923874 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff706921565     <main.main_Doors+55>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x692b10           6892304              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8925, 0x726f, 0x5109, 0x3ff6, 0x8925, 0x726f, 0x5109, 0x3ff6}, v8_half = {0x8925, 0x726f, 0x5109, 0x3ff6, 0x8925, 0x726f, 0x5109, 0x3ff6}, v4_float = {0x726f8925, 0x3ff65109, 0x726f8925, 0x3ff65109}, v2_double = {0x3ff65109726f8925, 0x3ff65109726f8925}, v16_int8 = {0x25, 0x89, 0x6f, 0x72, 0x9, 0x51, 0xf6, 0x3f, 0x25, 0x89, 0x6f, 0x72, 0x9, 0x51, 0xf6, 0x3f}, v8_int16 = {0x8925, 0x726f, 0x5109, 0x3ff6, 0x8925, 0x726f, 0x5109, 0x3ff6}, v4_int32 = {0x726f8925, 0x3ff65109, 0x726f8925, 0x3ff65109}, v2_int64 = {0x3ff65109726f8925, 0x3ff65109726f8925}, uint128 = 0x3ff65109726f89253ff65109726f8925}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf30, 0xc688, 0xb3c9, 0x3fb9, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf30, 0xc688, 0xb3c9, 0x3fb9, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6880f30, 0x3fb9b3c9, 0x0, 0x0}, v2_double = {0x3fb9b3c9c6880f30, 0x0}, v16_int8 = {0x30, 0xf, 0x88, 0xc6, 0xc9, 0xb3, 0xb9, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf30, 0xc688, 0xb3c9, 0x3fb9, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6880f30, 0x3fb9b3c9, 0x0, 0x0}, v2_int64 = {0x3fb9b3c9c6880f30, 0x0}, uint128 = 0x3fb9b3c9c6880f30}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9528310` and is now `0x692b10`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x95259c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x30e800`. `rip` was `0x7ff706921560` and is now `0x7ff706921565`. The instruction is 5 bytes long (`e8 0f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 844, line 141: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff706921565 <main.main_Doors+55>:    jmp    0x7ff7069214dc <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7069214dc     <main.main_Next>
  rbx 0x7ff706cb3490     140698947630224        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x692b10           6892304                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x30e800           3205120                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff706921565` and is now `0x7ff7069214dc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 844, line 113: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7069214dc <main.main_Next>:    call   0x7ff706923835 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e1     <main.main_Next+5>
  rbx 0x7ff706cb3490     140698947630224      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x692b10` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x30e800` and is now `0x246`. `rip` was `0x7ff7069214dc` and is now `0x7ff7069214e1`. The instruction is 5 bytes long (`e8 54 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 135 of 844, line 114: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e1 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e3     <main.main_Next+7>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7069214e1` and is now `0x7ff7069214e3`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 844, line 115: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7069214e3 <main.main_Next+7>:    je     0x7ff70692156a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214e9     <main.main_Next+13>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7069214e3` and is now `0x7ff7069214e9`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 844, line 116: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7069214e9 <main.main_Next+13>:    call   0x7ff70692359b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214ee     <main.main_Next+18>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x109              265                  * r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff706a3b07c`. `r11` was `0x246` and is now `0x5`. `rip` was `0x7ff7069214e9` and is now `0x7ff7069214ee`. The instruction is 5 bytes long (`e8 ad 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 138 of 844, line 117: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7069214ee <main.main_Next+18>:    call   0x7ff706923665 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214f3     <main.main_Next+23>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
* rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7069214ee` and is now `0x7ff7069214f3`. The instruction is 5 bytes long (`e8 72 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 139 of 844, line 118: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7069214f3 <main.main_Next+23>:    lea    rcx,[rip+0x11ceba]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7069214fa     <main.main_Next+30>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff706a3e3b4`. `rip` was `0x7ff7069214f3` and is now `0x7ff7069214fa`. The instruction is 7 bytes long (`48 8d 0d ba ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 844, line 119: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff7069214fa <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317aea]        # 0x7ff706c38fec <Move_X>
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921502     <main.main_Next+38>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38fec
0x7ff706c38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7069214fa` and is now `0x7ff706921502`. The instruction is 8 bytes long (`f3 0f 10 05 ea 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 141 of 844, line 120: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff706921502 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317ae6]        # 0x7ff706c38ff0 <Move_Y>
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150a     <main.main_Next+46>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) x/4xb 0x7ff706c38ff0
0x7ff706c38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff706c38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff706921502` and is now `0x7ff70692150a`. The instruction is 8 bytes long (`f3 0f 10 0d e6 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff706c38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 142 of 844, line 121: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff70692150a <main.main_Next+46>:    call   0x7ff706923b3a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692150f     <main.main_Next+51>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620      * r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff706a3b07c` and is now `0xa9d7d20`. `rip` was `0x7ff70692150a` and is now `0x7ff70692150f`. The instruction is 5 bytes long (`e8 2b 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 143 of 844, line 122: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff70692150f <main.main_Next+51>:    lea    rcx,[rip+0x11ce9e]        # 0x7ff706a3e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921516     <main.main_Next+58>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff706a3e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff70692150f` and is now `0x7ff706921516`. The instruction is 7 bytes long (`48 8d 0d 9e ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 844, line 123: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff706921516 <main.main_Next+58>:    call   0x7ff706923ba7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692151b     <main.main_Next+63>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff706a3e3b4     140698945053620        r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff706921516` and is now `0x7ff70692151b`. The instruction is 5 bytes long (`e8 8c 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 145 of 844, line 124: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff70692151b <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921520     <main.main_Next+68>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9d7d20          178093344              cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x6a3e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff706a3e3b4` and is now `0x45`. `rip` was `0x7ff70692151b` and is now `0x7ff706921520`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 844, line 125: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff706921520 <main.main_Next+68>:    call   0x7ff706921674 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921525     <main.main_Next+73>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9d7d20` and is now `0x7ff706a3b07c`. `rip` was `0x7ff706921520` and is now `0x7ff706921525`. The instruction is 5 bytes long (`e8 4f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 147 of 844, line 126: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff706921525 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921527     <main.main_Next+75>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff706921525` and is now `0x7ff706921527`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 844, line 127: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff706921527 <main.main_Next+75>:    je     0x7ff70692152e <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff70692152e     <main.main_Doors>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff706921527` and is now `0x7ff70692152e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 844, line 130: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff70692152e <main.main_Doors>:    call   0x7ff706921c27 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921533     <main.main_Doors+5>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff706a3b07c     140698945040508        cs     0x33               51
  rdx 0x44               68                     r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff70692152e` and is now `0x7ff706921533`. The instruction is 5 bytes long (`e8 f4 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 150 of 844, line 131: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff706921533 <main.main_Doors+5>:    call   0x7ff706924337 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff706921538     <main.main_Doors+10>
  rbx 0x7ff706cb3490     140698947630224        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x7ff706c39790     140698947131280      * r10 0x7ff706a3e64c     140698945054284        cs     0x33               51
* rdx 0x0                0                      r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658d90           6655376                es     0x2b               43
  rbp 0x7ff706cb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x658920           6654240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff706cb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff706cb3490
0x5ffe80:    0x0000000000000001    0x00007ff7069210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed55556, 0x0, 0x0, 0x0}, v2_double = {0x3ed55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x3ed5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed55556, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed55556, 0x0}, uint128 = 0x3ed55556}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49044000, 0x0, 0x0, 0x0}, v2_double = {0x49044000, 0x0}, v16_int8 = {0x0, 0x40, 0x4, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4904, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49044000, 0x0, 0x0, 0x0}, v2_int64 = {0x49044000, 0x0}, uint128 = 0x49044000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4543868, 0x0, 0x0, 0x0}, v2_double = {0xc4543868, 0x0}, v16_int8 = {0x68, 0x38, 0x54, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x3868, 0xc454, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4543868, 0x0, 0x0, 0x0}, v2_int64 = {0xc4543868, 0x0}, uint128 = 0xc4543868}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3f20000, 0x0, 0x0, 0x0}, v2_double = {0xc3f20000, 0x0}, v16_int8 = {0x0, 0x0, 0xf2, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3f2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3f20000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3f20000, 0x0}, uint128 = 0xc3f20000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4380000, 0x0, 0x0, 0x0}, v2_double = {0xc4380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc438, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4380000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4380000, 0x0}, uint128 = 0xc4380000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x7ff706c39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff706a3b07c` and is now `0x7ff706a3e64c`. `rip` was `0x7ff706921533` and is now `0x7ff706921538`. The instruction is 5 bytes long (`e8 ff 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 74 to 150 of the 844 steps of `things`.** You find all of them in the extra book [63-things.pdf](../textbook/steps/63-things.pdf).

---

## More Programs

The extra book [63-things.pdf](../textbook/steps/63-things.pdf) shows the steps of the other programs of this chapter, too: `barrels` (300), `broken` (844), `fixed` (844), `magnet` (132), `smoke` (104), `turn` (95).

[Back to Week 91](WEEK091.md)
