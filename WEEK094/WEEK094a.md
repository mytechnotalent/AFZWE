# Week 94a: Every Line and Every Step in GDB

This is the second notebook of [Week 94](WEEK094.md), *An Enemy That Thinks: Hunting, Aiming and Pain*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 93a](../WEEK093/WEEK093a.md) has stopped. There you also find the source code of `fight`, and the way into `gdb`.

#### Step 53 of 114, line 161: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff61bd3156a <main.main_Doors+45>:    call   0x7ff61bd342a7 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x96aa7f0          157984752            * rip    0x7ff61bd3156f     <main.main_Doors+50>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff61c0b6420` and is now `0x3f800000`. `rip` was `0x7ff61bd3156a` and is now `0x7ff61bd3156f`. The instruction is 5 bytes long (`e8 38 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 114, line 162: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff61bd3156f <main.main_Doors+50>:    call   0x7ff61bd32db9 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xaa010b0          178262192            * rip    0x7ff61bd31574     <main.main_Doors+55>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x9624550          157435216            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x0}, v2_double = {0xea0, 0x0}, v16_int8 = {0xa0, 0xe, 0x0 <repeats 14 times>}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x0}, v2_int64 = {0xea0, 0x0}, uint128 = 0xea0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff61c0bb088` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff61c0bb088` and is now `0x9624550`. `r8` was `0x96aa7f0` and is now `0xaa010b0`. `r9` was `0x96aa7f0` and is now `0x1405`. `r10` was `0x9730fd0` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff61bd3156f` and is now `0x7ff61bd31574`. The instruction is 5 bytes long (`e8 45 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 114, line 163: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff61bd31574 <main.main_Doors+55>:    call   0x7ff61bd34a2e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x965e000          157671424            * rip    0x7ff61bd31579     <main.main_Doors+60>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x96609a0          157682080              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x96609a0`. `rdx` was `0x9624550` and is now `0x5ffe28`. `r8` was `0xaa010b0` and is now `0x965e000`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff61bd31574` and is now `0x7ff61bd31579`. The instruction is 5 bytes long (`e8 b5 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 114, line 164: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x7ff61bd31579 <main.main_Doors+60>:    call   0x7ff61bd35763 <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x7ff61c0bb088     140695009210504      * r8  0x96aa7f0          157984752            * rip    0x7ff61bd3157e     <main.main_Doors+65>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61c0bb088     140695009210504      * r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff61c0bb088`. `rcx` was `0x96609a0` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x7ff61c0bb088`. `r8` was `0x965e000` and is now `0x96aa7f0`. `r9` was `0x0` and is now `0x96aa7f0`. `r10` was `0x4` and is now `0x9730fd0`. `r11` was `0x0` and is now `0x7ff61c0b6728`. `rip` was `0x7ff61bd31579` and is now `0x7ff61bd3157e`. The instruction is 5 bytes long (`e8 e5 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 114, line 165: `mov r8d, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff61bd3157e <main.main_Doors+65>:    mov    r8d,DWORD PTR [rip+0x11cabb]        # 0x7ff61be4e040 <Health>
(gdb) x/4xb 0x7ff61be4e040
0x7ff61be4e040 <Health>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504      * r8  0x64               100                  * rip    0x7ff61bd31585     <main.main_Doors+72>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61be4e040
0x7ff61be4e040 <Health>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4e040`. It copies 4 bytes from the memory at `[Health]` into `r8d`. The number is 100 (in hex `0x64`). Before, `r8d` held `0x96aa7f0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x96aa7f0` and is now `0x64`. `rip` was `0x7ff61bd3157e` and is now `0x7ff61bd31585`. The instruction is 7 bytes long (`44 8b 05 bb ca 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61be4e040`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 58 of 114, line 166: `lea rcx, [Written]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff61bd31585 <main.main_Doors+72>:    lea    rcx,[rip+0x16eaa4]        # 0x7ff61bea0030 <Written>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x64               100                  * rip    0x7ff61bd3158c     <main.main_Doors+79>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
* rcx 0x7ff61bea0030     140695007002672        r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61bea0030` goes into `rcx`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff61bea0030`. `rip` was `0x7ff61bd31585` and is now `0x7ff61bd3158c`. The instruction is 7 bytes long (`48 8d 0d a4 ea 16 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 114, line 167: `lea rdx, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x7ff61bd3158c <main.main_Doors+79>:    lea    rdx,[rip+0x119abf]        # 0x7ff61be4b052 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x64               100                  * rip    0x7ff61bd31593     <main.main_Doors+86>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61be4b052     140695006654546        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b052` goes into `rdx`. This is the address of `Form`.
- **Registers:**  `rdx` was `0x7ff61c0bb088` and is now `0x7ff61be4b052`. `rip` was `0x7ff61bd3158c` and is now `0x7ff61bd31593`. The instruction is 7 bytes long (`48 8d 15 bf 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 114, line 168: `call sprintf`

*write the line into memory*

```text
(gdb) x/i $rip
=> 0x7ff61bd31593 <main.main_Doors+86>:    call   0x7ff61be49bc0 <sprintf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r8  0x0                0                    * rip    0x7ff61bd31598     <main.main_Doors+91>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x7ff61be4b05b     140695006654555      * eflags 0x206              [ PF IF ]
* rcx 0xa4341363f71f0000 -6614640632631721984 * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x5ffb7d           6290301              * r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `sprintf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff61c0bb088` and is now `0xa`. `rcx` was `0x7ff61bea0030` and is now `0xa4341363f71f0000`. `rdx` was `0x7ff61be4b052` and is now `0x5ffb7d`. `r8` was `0x64` and is now `0x0`. `r9` was `0x96aa7f0` and is now `0x7ff61be4b05b`. `r10` was `0x9730fd0` and is now `0x7ffd15eb0000`. `r11` was `0x7ff61c0b6728` and is now `0x30`. `rip` was `0x7ff61bd31593` and is now `0x7ff61bd31598`. The instruction is 5 bytes long (`e8 28 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 114, line 169: `lea rcx, [Written]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff61bd31598 <main.main_Doors+91>:    lea    rcx,[rip+0x16ea91]        # 0x7ff61bea0030 <Written>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x0                0                    * rip    0x7ff61bd3159f     <main.main_Doors+98>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
* rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x5ffb7d           6290301                r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61bea0030` goes into `rcx`.
- **Registers:**  `rcx` was `0xa4341363f71f0000` and is now `0x7ff61bea0030`. `rip` was `0x7ff61bd31598` and is now `0x7ff61bd3159f`. The instruction is 7 bytes long (`48 8d 0d 91 ea 16 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 114, line 170: `mov edx, 20`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff61bd3159f <main.main_Doors+98>:    mov    edx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x0                0                    * rip    0x7ff61bd315a4     <main.main_Doors+10…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 20 (in hex `0x14`) into `edx`. That fills 4 bytes. Before, `edx` held `0x5ffb7d`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x5ffb7d` and is now `0x14`. `rip` was `0x7ff61bd3159f` and is now `0x7ff61bd315a4`. The instruction is 5 bytes long (`ba 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 114, line 171: `mov r8d, 16`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff61bd315a4 <main.main_Doors+103>:    mov    r8d,0x10
(gdb) stepi
(gdb) info registers
  rax 0xa                10                   * r8  0x10               16                   * rip    0x7ff61bd315aa     <main.main_Doors+10…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 16 (in hex `0x10`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x0` and is now `0x10`. `rip` was `0x7ff61bd315a4` and is now `0x7ff61bd315aa`. The instruction is 6 bytes long (`41 b8 10 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 114, line 172: `mov r9d, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff61bd315aa <main.main_Doors+109>:    mov    r9d,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x10               16                   * rip    0x7ff61bd315b0     <main.main_Doors+11…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x14               20                     eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 20 (in hex `0x14`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x1be4b05b`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ff61be4b05b` and is now `0x14`. `rip` was `0x7ff61bd315aa` and is now `0x7ff61bd315b0`. The instruction is 6 bytes long (`41 b9 14 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 114, line 173: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff61bd315b0 <main.main_Doors+115>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x10               16                   * rip    0x7ff61bd315b8     <main.main_Doors+12…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x14               20                     eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff61bd315b0` and is now `0x7ff61bd315b8`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 66 of 114, line 174: `call DrawText`

*draw the text*

```text
(gdb) x/i $rip
=> 0x7ff61bd315b8 <main.main_Doors+123>:    call   0x7ff61be03b50 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x100              256                  * r8  0x96aa7f0          157984752            * rip    0x7ff61bd315bd     <main.main_Doors+12…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752              eflags 0x206              [ PF IF ]
* rcx 0xaa1ab10          178367248            * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x0                0                    * r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42cc0000, 0x0, 0x0, 0x0}, v2_double = {0x42cc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xcc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42cc0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42cc0000, 0x0}, uint128 = 0x42cc0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_double = {0x3f2c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x2c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2c0000, 0x0}, uint128 = 0x3f2c0000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x100`. `rcx` was `0x7ff61bea0030` and is now `0xaa1ab10`. `rdx` was `0x14` and is now `0x0`. `r8` was `0x10` and is now `0x96aa7f0`. `r9` was `0x14` and is now `0x96aa7f0`. `r10` was `0x7ffd15eb0000` and is now `0x9730fd0`. `r11` was `0x30` and is now `0x41200000`. `rip` was `0x7ff61bd315b8` and is now `0x7ff61bd315bd`. The instruction is 5 bytes long (`e8 93 25 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 114, line 175: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff61bd315bd <main.main_Doors+128>:    call   0x7ff61bd338d4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff61bd315c2     <main.main_Doors+13…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x71c810           7456784              * r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                    * r11 0x260800           2492416                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x100` and is now `0x1`. `rcx` was `0xaa1ab10` and is now `0x71c810`. `r8` was `0x96aa7f0` and is now `0x0`. `r9` was `0x96aa7f0` and is now `0x0`. `r10` was `0x9730fd0` and is now `0xc1f0`. `r11` was `0x41200000` and is now `0x260800`. `rip` was `0x7ff61bd315bd` and is now `0x7ff61bd315c2`. The instruction is 5 bytes long (`e8 12 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 114, line 176: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff61bd315c2 <main.main_Doors+133>:    jmp    0x7ff61bd314eb <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff61bd314eb     <main.main_Next>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x71c810           7456784                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x260800           2492416                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff61bd315c2` and is now `0x7ff61bd314eb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 114, line 135: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff61bd314eb <main.main_Next>:    call   0x7ff61bd33895 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f0     <main.main_Next+5>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x71c810` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x260800` and is now `0x246`. `rip` was `0x7ff61bd314eb` and is now `0x7ff61bd314f0`. The instruction is 5 bytes long (`e8 a5 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 114, line 136: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f0 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f2     <main.main_Next+7>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff61bd314f0` and is now `0x7ff61bd314f2`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 114, line 137: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f2 <main.main_Next+7>:    je     0x7ff61bd315c7 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f8     <main.main_Next+13>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61bd314f2` and is now `0x7ff61bd314f8`. The instruction is 6 bytes long (`0f 84 cf 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 114, line 138: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f8 <main.main_Next+13>:    call   0x7ff61bd335fb <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314fd     <main.main_Next+18>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff61be4b084     140695006654596        cs     0x33               51
* rdx 0x109              265                  * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff61be4b084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff61bd314f8` and is now `0x7ff61bd314fd`. The instruction is 5 bytes long (`e8 fe 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 114, line 139: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314fd <main.main_Next+18>:    call   0x7ff61bd336c5 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31502     <main.main_Next+23>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
* rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff61bd314fd` and is now `0x7ff61bd31502`. The instruction is 5 bytes long (`e8 c3 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 114, line 140: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff61bd31502 <main.main_Next+23>:    lea    rcx,[rip+0x11cebb]        # 0x7ff61be4e3c4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31509     <main.main_Next+30>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4e3c4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff61be4e3c4`. `rip` was `0x7ff61bd31502` and is now `0x7ff61bd31509`. The instruction is 7 bytes long (`48 8d 0d bb ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 114, line 141: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff61bd31509 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317b0b]        # 0x7ff61c04901c <Move_X>
(gdb) x/4xb 0x7ff61c04901c
0x7ff61c04901c <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31511     <main.main_Next+38>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61c04901c
0x7ff61c04901c <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61c04901c`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff61bd31509` and is now `0x7ff61bd31511`. The instruction is 8 bytes long (`f3 0f 10 05 0b 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61c04901c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 76 of 114, line 142: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff61bd31511 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317b07]        # 0x7ff61c049020 <Move_Y>
(gdb) x/4xb 0x7ff61c049020
0x7ff61c049020 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31519     <main.main_Next+46>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61c049020
0x7ff61c049020 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61c049020`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff61bd31511` and is now `0x7ff61bd31519`. The instruction is 8 bytes long (`f3 0f 10 0d 07 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61c049020`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 77 of 114, line 143: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff61bd31519 <main.main_Next+46>:    call   0x7ff61bd33b9a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3151e     <main.main_Next+51>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716      * r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff61be4b084` and is now `0xaa07460`. `rip` was `0x7ff61bd31519` and is now `0x7ff61bd3151e`. The instruction is 5 bytes long (`e8 7c 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 114, line 144: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff61bd3151e <main.main_Next+51>:    lea    rcx,[rip+0x11ce9f]        # 0x7ff61be4e3c4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31525     <main.main_Next+58>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4e3c4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff61bd3151e` and is now `0x7ff61bd31525`. The instruction is 7 bytes long (`48 8d 0d 9f ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 114, line 145: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff61bd31525 <main.main_Next+58>:    call   0x7ff61bd33c07 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3152a     <main.main_Next+63>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd31525` and is now `0x7ff61bd3152a`. The instruction is 5 bytes long (`e8 dd 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 114, line 146: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff61bd3152a <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3152f     <main.main_Next+68>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x1be4e3c4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff61be4e3c4` and is now `0x45`. `rip` was `0x7ff61bd3152a` and is now `0x7ff61bd3152f`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 114, line 147: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff61bd3152f <main.main_Next+68>:    call   0x7ff61bd316d4 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31534     <main.main_Next+73>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xaa07460` and is now `0x7ff61be4b084`. `rip` was `0x7ff61bd3152f` and is now `0x7ff61bd31534`. The instruction is 5 bytes long (`e8 a0 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 114, line 148: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff61bd31534 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31536     <main.main_Next+75>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff61bd31534` and is now `0x7ff61bd31536`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 114, line 149: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff61bd31536 <main.main_Next+75>:    je     0x7ff61bd3153d <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3153d     <main.main_Doors>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61bd31536` and is now `0x7ff61bd3153d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 114, line 152: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff61bd3153d <main.main_Doors>:    call   0x7ff61bd31c87 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31542     <main.main_Doors+5>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd3153d` and is now `0x7ff61bd31542`. The instruction is 5 bytes long (`e8 45 07 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 114, line 153: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff61bd31542 <main.main_Doors+5>:    call   0x7ff61bd356df <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31547     <main.main_Doors+10>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff61bd31542` and is now `0x7ff61bd31547`. The instruction is 5 bytes long (`e8 98 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 114, line 154: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff61bd31547 <main.main_Doors+10>:    call   0x7ff61bd34397 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3154c     <main.main_Doors+15>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff61c0497c0     140695008745408      * r10 0x7ff61be4e65c     140695006668380        cs     0x33               51
* rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3e2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3e2aaaab, 0x0}, uint128 = 0x3e2aaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff61c0497c0`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff61be4b084` and is now `0x7ff61be4e65c`. `rip` was `0x7ff61bd31547` and is now `0x7ff61bd3154c`. The instruction is 5 bytes long (`e8 4b 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 114, line 155: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff61bd3154c <main.main_Doors+15>:    call   0x7ff61bd337bf <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31551     <main.main_Doors+20>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff61c0497c0     140695008745408        r10 0x7ff61be4e65c     140695006668380        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rip` was `0x7ff61bd3154c` and is now `0x7ff61bd31551`. The instruction is 5 bytes long (`e8 6e 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 114, line 156: `call Step_Enemies`

*the enemies live*

```text
(gdb) x/i $rip
=> 0x7ff61bd31551 <main.main_Doors+20>:    call   0x7ff61bd320bc <Step_Enemies>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31556     <main.main_Doors+25>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0xaa08060          178290784            * r10 0x0                0                      cs     0x33               51
* rdx 0x7ff61c0b676c     140695009191788      * r11 0xaa022e0          178266848              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x470a0000, 0x0, 0x0, 0x0}, v2_double = {0x470a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x470a0000, 0x0, 0x0, 0x0}, v2_int64 = {0x470a0000, 0x0}, uint128 = 0x470a0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x48e42000, 0x0, 0x0, 0x0}, v2_double = {0x48e42000, 0x0}, v16_int8 = {0x0, 0x20, 0xe4, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x48e42000, 0x0, 0x0, 0x0}, v2_int64 = {0x48e42000, 0x0}, uint128 = 0x48e42000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43740000, 0x0, 0x0, 0x0}, v2_double = {0x43740000, 0x0}, v16_int8 = {0x0, 0x0, 0x74, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43740000, 0x0, 0x0, 0x0}, v2_int64 = {0x43740000, 0x0}, uint128 = 0x43740000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44120000, 0x0, 0x0, 0x0}, v2_double = {0x44120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44120000, 0x0, 0x0, 0x0}, v2_int64 = {0x44120000, 0x0}, uint128 = 0x44120000}
```

- **What:** It calls a function that we did not write: `Step_Enemies`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff61c0497c0` and is now `0xaa08060`. `rdx` was `0x0` and is now `0x7ff61c0b676c`. `r10` was `0x7ff61be4e65c` and is now `0x0`. `r11` was `0x2` and is now `0xaa022e0`. `rip` was `0x7ff61bd31551` and is now `0x7ff61bd31556`. The instruction is 5 bytes long (`e8 66 0b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 114, line 157: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff61bd31556 <main.main_Doors+25>:    call   0x7ff61bd349e2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9619100          157389056            * rip    0x7ff61bd3155b     <main.main_Doors+30>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x96191c0          157389248              r10 0x0                0                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xaa08060` and is now `0x96191c0`. `rdx` was `0x7ff61c0b676c` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9619100`. `r9` was `0x10000` and is now `0x0`. `r11` was `0xaa022e0` and is now `0x0`. `rip` was `0x7ff61bd31556` and is now `0x7ff61bd3155b`. The instruction is 5 bytes long (`e8 87 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 114, line 158: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff61bd3155b <main.main_Doors+30>:    call   0x7ff61bd32da4 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xaa010b0          178262192            * rip    0x7ff61bd31560     <main.main_Doors+35>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x0                0                      cs     0x33               51
* rdx 0x9827e90          159547024              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x96191c0` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0x9827e90`. `r8` was `0x9619100` and is now `0xaa010b0`. `rip` was `0x7ff61bd3155b` and is now `0x7ff61bd31560`. The instruction is 5 bytes long (`e8 44 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 114, line 159: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff61bd31560 <main.main_Doors+35>:    call   0x7ff61bd350a7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff61c0bb088     140695009210504      * r8  0x96aa7f0          157984752            * rip    0x7ff61bd31565     <main.main_Doors+40>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff61c0bb088`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x9827e90` and is now `0x0`. `r8` was `0xaa010b0` and is now `0x96aa7f0`. `r9` was `0x0` and is now `0x96aa7f0`. `r10` was `0x0` and is now `0x9730fd0`. `rip` was `0x7ff61bd31560` and is now `0x7ff61bd31565`. The instruction is 5 bytes long (`e8 42 3b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 114, line 160: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff61bd31565 <main.main_Doors+40>:    call   0x7ff61bd326ed <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x96aa7f0          157984752            * rip    0x7ff61bd3156a     <main.main_Doors+45>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61c0bb088     140695009210504      * r11 0x7ff61c0b6420     140695009190944        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff61c0bb088`. `r11` was `0x0` and is now `0x7ff61c0b6420`. `rip` was `0x7ff61bd31565` and is now `0x7ff61bd3156a`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 114, line 161: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff61bd3156a <main.main_Doors+45>:    call   0x7ff61bd342a7 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x96aa7f0          157984752            * rip    0x7ff61bd3156f     <main.main_Doors+50>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff61c0b6420` and is now `0x3f800000`. `rip` was `0x7ff61bd3156a` and is now `0x7ff61bd3156f`. The instruction is 5 bytes long (`e8 38 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 114, line 162: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff61bd3156f <main.main_Doors+50>:    call   0x7ff61bd32db9 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xaa010b0          178262192            * rip    0x7ff61bd31574     <main.main_Doors+55>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x9624550          157435216            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff61c0bb088` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff61c0bb088` and is now `0x9624550`. `r8` was `0x96aa7f0` and is now `0xaa010b0`. `r9` was `0x96aa7f0` and is now `0x1405`. `r10` was `0x9730fd0` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff61bd3156f` and is now `0x7ff61bd31574`. The instruction is 5 bytes long (`e8 45 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 114, line 163: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff61bd31574 <main.main_Doors+55>:    call   0x7ff61bd34a2e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9666400          157705216            * rip    0x7ff61bd31579     <main.main_Doors+60>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9668d00          157715712              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9668d00`. `rdx` was `0x9624550` and is now `0x5ffe28`. `r8` was `0xaa010b0` and is now `0x9666400`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff61bd31574` and is now `0x7ff61bd31579`. The instruction is 5 bytes long (`e8 b5 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 114, line 164: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x7ff61bd31579 <main.main_Doors+60>:    call   0x7ff61bd35763 <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x7ff61c0bb088     140695009210504      * r8  0x96aa7f0          157984752            * rip    0x7ff61bd3157e     <main.main_Doors+65>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61c0bb088     140695009210504      * r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff61c0bb088`. `rcx` was `0x9668d00` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x7ff61c0bb088`. `r8` was `0x9666400` and is now `0x96aa7f0`. `r9` was `0x0` and is now `0x96aa7f0`. `r10` was `0x4` and is now `0x9730fd0`. `r11` was `0x0` and is now `0x7ff61c0b6728`. `rip` was `0x7ff61bd31579` and is now `0x7ff61bd3157e`. The instruction is 5 bytes long (`e8 e5 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 114, line 165: `mov r8d, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff61bd3157e <main.main_Doors+65>:    mov    r8d,DWORD PTR [rip+0x11cabb]        # 0x7ff61be4e040 <Health>
(gdb) x/4xb 0x7ff61be4e040
0x7ff61be4e040 <Health>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504      * r8  0x64               100                  * rip    0x7ff61bd31585     <main.main_Doors+72>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61be4e040
0x7ff61be4e040 <Health>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4e040`. It copies 4 bytes from the memory at `[Health]` into `r8d`. The number is 100 (in hex `0x64`). Before, `r8d` held `0x96aa7f0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x96aa7f0` and is now `0x64`. `rip` was `0x7ff61bd3157e` and is now `0x7ff61bd31585`. The instruction is 7 bytes long (`44 8b 05 bb ca 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61be4e040`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 98 of 114, line 166: `lea rcx, [Written]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff61bd31585 <main.main_Doors+72>:    lea    rcx,[rip+0x16eaa4]        # 0x7ff61bea0030 <Written>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x64               100                  * rip    0x7ff61bd3158c     <main.main_Doors+79>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
* rcx 0x7ff61bea0030     140695007002672        r10 0x9730fd0          158535632              cs     0x33               51
  rdx 0x7ff61c0bb088     140695009210504        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61bea0030` goes into `rcx`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff61bea0030`. `rip` was `0x7ff61bd31585` and is now `0x7ff61bd3158c`. The instruction is 7 bytes long (`48 8d 0d a4 ea 16 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 114, line 167: `lea rdx, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x7ff61bd3158c <main.main_Doors+79>:    lea    rdx,[rip+0x119abf]        # 0x7ff61be4b052 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x64               100                  * rip    0x7ff61bd31593     <main.main_Doors+86>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61be4b052     140695006654546        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b052` goes into `rdx`. This is the address of `Form`.
- **Registers:**  `rdx` was `0x7ff61c0bb088` and is now `0x7ff61be4b052`. `rip` was `0x7ff61bd3158c` and is now `0x7ff61bd31593`. The instruction is 7 bytes long (`48 8d 15 bf 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 114, line 168: `call sprintf`

*write the line into memory*

```text
(gdb) x/i $rip
=> 0x7ff61bd31593 <main.main_Doors+86>:    call   0x7ff61be49bc0 <sprintf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r8  0x0                0                    * rip    0x7ff61bd31598     <main.main_Doors+91>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x7ff61be4b05b     140695006654555      * eflags 0x206              [ PF IF ]
* rcx 0xa4341363f71f0000 -6614640632631721984 * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x5ffb7d           6290301              * r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `sprintf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff61c0bb088` and is now `0xa`. `rcx` was `0x7ff61bea0030` and is now `0xa4341363f71f0000`. `rdx` was `0x7ff61be4b052` and is now `0x5ffb7d`. `r8` was `0x64` and is now `0x0`. `r9` was `0x96aa7f0` and is now `0x7ff61be4b05b`. `r10` was `0x9730fd0` and is now `0x7ffd15eb0000`. `r11` was `0x7ff61c0b6728` and is now `0x30`. `rip` was `0x7ff61bd31593` and is now `0x7ff61bd31598`. The instruction is 5 bytes long (`e8 28 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 114, line 169: `lea rcx, [Written]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff61bd31598 <main.main_Doors+91>:    lea    rcx,[rip+0x16ea91]        # 0x7ff61bea0030 <Written>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x0                0                    * rip    0x7ff61bd3159f     <main.main_Doors+98>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
* rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x5ffb7d           6290301                r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61bea0030` goes into `rcx`.
- **Registers:**  `rcx` was `0xa4341363f71f0000` and is now `0x7ff61bea0030`. `rip` was `0x7ff61bd31598` and is now `0x7ff61bd3159f`. The instruction is 7 bytes long (`48 8d 0d 91 ea 16 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 114, line 170: `mov edx, 20`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff61bd3159f <main.main_Doors+98>:    mov    edx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x0                0                    * rip    0x7ff61bd315a4     <main.main_Doors+10…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 20 (in hex `0x14`) into `edx`. That fills 4 bytes. Before, `edx` held `0x5ffb7d`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x5ffb7d` and is now `0x14`. `rip` was `0x7ff61bd3159f` and is now `0x7ff61bd315a4`. The instruction is 5 bytes long (`ba 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 114, line 171: `mov r8d, 16`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff61bd315a4 <main.main_Doors+103>:    mov    r8d,0x10
(gdb) stepi
(gdb) info registers
  rax 0xa                10                   * r8  0x10               16                   * rip    0x7ff61bd315aa     <main.main_Doors+10…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x7ff61be4b05b     140695006654555        eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 16 (in hex `0x10`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x0` and is now `0x10`. `rip` was `0x7ff61bd315a4` and is now `0x7ff61bd315aa`. The instruction is 6 bytes long (`41 b8 10 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 114, line 172: `mov r9d, 20`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff61bd315aa <main.main_Doors+109>:    mov    r9d,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x10               16                   * rip    0x7ff61bd315b0     <main.main_Doors+11…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x14               20                     eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 20 (in hex `0x14`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x1be4b05b`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ff61be4b05b` and is now `0x14`. `rip` was `0x7ff61bd315aa` and is now `0x7ff61bd315b0`. The instruction is 6 bytes long (`41 b9 14 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 114, line 173: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff61bd315b0 <main.main_Doors+115>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x10               16                   * rip    0x7ff61bd315b8     <main.main_Doors+12…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x14               20                     eflags 0x206              [ PF IF ]
  rcx 0x7ff61bea0030     140695007002672        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x14               20                     r11 0x30               48                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff61bd315b0` and is now `0x7ff61bd315b8`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe70`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 106 of 114, line 174: `call DrawText`

*draw the text*

```text
(gdb) x/i $rip
=> 0x7ff61bd315b8 <main.main_Doors+123>:    call   0x7ff61be03b50 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x100              256                  * r8  0x96aa7f0          157984752            * rip    0x7ff61bd315bd     <main.main_Doors+12…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752              eflags 0x206              [ PF IF ]
* rcx 0xaa1ab10          178367248            * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x0                0                    * r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42cc0000, 0x0, 0x0, 0x0}, v2_double = {0x42cc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xcc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42cc0000, 0x0, 0x0, 0x0}, v2_int64 = {0x42cc0000, 0x0}, uint128 = 0x42cc0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_double = {0x3f2c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x2c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2c0000, 0x0}, uint128 = 0x3f2c0000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x100`. `rcx` was `0x7ff61bea0030` and is now `0xaa1ab10`. `rdx` was `0x14` and is now `0x0`. `r8` was `0x10` and is now `0x96aa7f0`. `r9` was `0x14` and is now `0x96aa7f0`. `r10` was `0x7ffd15eb0000` and is now `0x9730fd0`. `r11` was `0x30` and is now `0x41200000`. `rip` was `0x7ff61bd315b8` and is now `0x7ff61bd315bd`. The instruction is 5 bytes long (`e8 93 25 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 114, line 175: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff61bd315bd <main.main_Doors+128>:    call   0x7ff61bd338d4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff61bd315c2     <main.main_Doors+13…
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x71c810           7456784              * r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                    * r11 0x260800           2492416                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3257, 0xc6b6, 0x8656, 0x3ffd, 0x3257, 0xc6b6, 0x8656, 0x3ffd}, v8_half = {0x3257, 0xc6b6, 0x8656, 0x3ffd, 0x3257, 0xc6b6, 0x8656, 0x3ffd}, v4_float = {0xc6b63257, 0x3ffd8656, 0xc6b63257, 0x3ffd8656}, v2_double = {0x3ffd8656c6b63257, 0x3ffd8656c6b63257}, v16_int8 = {0x57, 0x32, 0xb6, 0xc6, 0x56, 0x86, 0xfd, 0x3f, 0x57, 0x32, 0xb6, 0xc6, 0x56, 0x86, 0xfd, 0x3f}, v8_int16 = {0x3257, 0xc6b6, 0x8656, 0x3ffd, 0x3257, 0xc6b6, 0x8656, 0x3ffd}, v4_int32 = {0xc6b63257, 0x3ffd8656, 0xc6b63257, 0x3ffd8656}, v2_int64 = {0x3ffd8656c6b63257, 0x3ffd8656c6b63257}, uint128 = 0x3ffd8656c6b632573ffd8656c6b63257}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4198, 0xedc6, 0xdce1, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4198, 0xedc6, 0xdce1, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xedc64198, 0x3fc7dce1, 0x0, 0x0}, v2_double = {0x3fc7dce1edc64198, 0x0}, v16_int8 = {0x98, 0x41, 0xc6, 0xed, 0xe1, 0xdc, 0xc7, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4198, 0xedc6, 0xdce1, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xedc64198, 0x3fc7dce1, 0x0, 0x0}, v2_int64 = {0x3fc7dce1edc64198, 0x0}, uint128 = 0x3fc7dce1edc64198}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100` and is now `0x1`. `rcx` was `0xaa1ab10` and is now `0x71c810`. `r8` was `0x96aa7f0` and is now `0x0`. `r9` was `0x96aa7f0` and is now `0x0`. `r10` was `0x9730fd0` and is now `0x1`. `r11` was `0x41200000` and is now `0x260800`. `rip` was `0x7ff61bd315bd` and is now `0x7ff61bd315c2`. The instruction is 5 bytes long (`e8 12 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 114, line 176: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff61bd315c2 <main.main_Doors+133>:    jmp    0x7ff61bd314eb <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff61bd314eb     <main.main_Next>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x71c810           7456784                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x260800           2492416                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x0000000000000064    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff61bd315c2` and is now `0x7ff61bd314eb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+162
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+375
(gdb) continue
```

#### Step 109 of 114, line 178: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff61bd315c7 <main.main_Close>:    call   0x7ff61bd338e2 <Close_Screen>
(gdb) nexti
[Thread 16332.0x1efc exited with code 0]
[Thread 16332.0x2278 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd315cc     <main.main_Pop_Regi…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff61be64aa3     140695006759587        cs     0x33               51
* rdx 0x7ff61be64aa3     140695006759587      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x000000000000005e    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x71c810` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff61be64aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x5b` and is now `0x7ff61be64aa3`. `r11` was `0x260800` and is now `0x246`. `rip` was `0x7ff61bd315c7` and is now `0x7ff61bd315cc`. The instruction is 5 bytes long (`e8 16 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 110 of 114, line 180: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff61bd315cc <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd315ce     <main.main_Pop_Regi…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff61be64aa3     140695006759587        cs     0x33               51
  rdx 0x7ff61be64aa3     140695006759587        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x000000000000005e    0x00000000096aa7f0
0x5ffe70:    0x00000000ff88ff39    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff61bd315cc` and is now `0x7ff61bd315ce`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 114, line 181: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff61bd315ce <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd315d2     <main.main_Pop_Regi…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff61be64aa3     140695006759587        cs     0x33               51
  rdx 0x7ff61be64aa3     140695006759587        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff61bd310c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff61be48200    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff61bd315ce` and is now `0x7ff61bd315d2`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 112 of 114, line 182: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff61bd315d2 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd310c9     <__tmainCRTStartup+…
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff61be64aa3     140695006759587        cs     0x33               51
  rdx 0x7ff61be64aa3     140695006759587        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff61be48200
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61bd310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff61bd315d2` and is now `0x7ff61bd310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d3 1b f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+230
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 113 of 114, line 149: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff61bd31536 <main.main_Next+75>:    je     0x7ff61bd3153d <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31538     <main.main_Next+77>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778e30           7835184                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7789c0           7834048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61bd31536` and is now `0x7ff61bd31538`. The instruction is 2 bytes long (`74 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 114, line 150: `call Use_Hand`

*use what is in front*

```text
(gdb) x/i $rip
=> 0x7ff61bd31538 <main.main_Next+77>:    call   0x7ff61bd31ae3 <Use_Hand>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3153d     <main.main_Doors>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x984ce20          159698464              r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778e30           7835184                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7789c0           7834048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900022, 0x0, 0x0, 0x0}, v2_double = {0x42900022, 0x0}, v16_int8 = {0x22, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900022, 0x0, 0x0, 0x0}, v2_int64 = {0x42900022, 0x0}, uint128 = 0x42900022}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43740000, 0x0, 0x0, 0x0}, v2_double = {0x43740000, 0x0}, v16_int8 = {0x0, 0x0, 0x74, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43740000, 0x0, 0x0, 0x0}, v2_int64 = {0x43740000, 0x0}, uint128 = 0x43740000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44120000, 0x0, 0x0, 0x0}, v2_double = {0x44120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44120000, 0x0, 0x0, 0x0}, v2_int64 = {0x44120000, 0x0}, uint128 = 0x44120000}
```

- **What:** It calls a function that we did not write: `Use_Hand`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x984ce20`. `rip` was `0x7ff61bd31538` and is now `0x7ff61bd3153d`. The instruction is 5 bytes long (`e8 a6 05 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 53 to 114 of the 114 steps of `fight`.** You find all of them in the extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf).

---

## More Programs

The extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf) shows the steps of the other programs of this chapter, too: `broken` (112), `crowd` (159), `fixed` (114), `immortal` (116), `slow` (134), `states` (110).

[Back to Week 94](WEEK094.md)
