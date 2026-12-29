# Week 89a: Every Line and Every Step in GDB

This is the second notebook of [Week 89](WEEK089.md), *Doors and Lifts: The Hand and Things That Move*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 88a](../WEEK088/WEEK088a.md) has stopped. There you also find the source code of `doors`, and the way into `gdb`.

#### Step 38 of 75, line 120: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff63dad1515 <main.main_Doors+10>:    call   0x7ff63dad4952 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x85da300          140354304            * rip    0x7ff63dad151a     <main.main_Doors+15>
  rbx 0x7ff63de63490     140695577179280      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x85da3c0          140354496              r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_double = {0x3f80003c, 0xc2c8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xc8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_int64 = {0x3f80003c, 0xc2c8ab0900000000}, uint128 = 0xc2c8ab0900000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x85da3c0`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x85da300`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff63dad1515` and is now `0x7ff63dad151a`. The instruction is 5 bytes long (`e8 38 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 75, line 121: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff63dad151a <main.main_Doors+15>:    call   0x7ff63dad2d14 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x867a670          141010544            * rip    0x7ff63dad151f     <main.main_Doors+20>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0xaaff8c0          179304640              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x85da3c0` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaaff8c0`. `r8` was `0x85da300` and is now `0x867a670`. `rip` was `0x7ff63dad151a` and is now `0x7ff63dad151f`. The instruction is 5 bytes long (`e8 f5 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 75, line 122: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff63dad151f <main.main_Doors+20>:    call   0x7ff63dad5017 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff63de5b048     140695577145416      * r8  0x864d470          140825712            * rip    0x7ff63dad1524     <main.main_Doors+25>
  rbx 0x7ff63de63490     140695577179280      * r9  0x864d470          140825712            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xa970080          177668224              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff63de5b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaaff8c0` and is now `0x0`. `r8` was `0x867a670` and is now `0x864d470`. `r9` was `0x0` and is now `0x864d470`. `r10` was `0x7ff63dbeb084` and is now `0xa970080`. `rip` was `0x7ff63dad151f` and is now `0x7ff63dad1524`. The instruction is 5 bytes long (`e8 f3 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 75, line 123: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff63dad1524 <main.main_Doors+25>:    call   0x7ff63dad265d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff63de5b048     140695577145416        r8  0x864d470          140825712            * rip    0x7ff63dad1529     <main.main_Doors+30>
  rbx 0x7ff63de63490     140695577179280        r9  0x864d470          140825712              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xa970080          177668224              cs     0x33               51
* rdx 0x7ff63de5b048     140695577145416      * r11 0x7ff63de563f0     140695577125872        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff63de5b048`. `r11` was `0x0` and is now `0x7ff63de563f0`. `rip` was `0x7ff63dad1524` and is now `0x7ff63dad1529`. The instruction is 5 bytes long (`e8 34 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 75, line 124: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff63dad1529 <main.main_Doors+30>:    call   0x7ff63dad2d29 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x867a670          141010544            * rip    0x7ff63dad152e     <main.main_Doors+35>
  rbx 0x7ff63de63490     140695577179280      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x8639ef0          140746480            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x0}, v2_double = {0xd08, 0x0}, v16_int8 = {0x8, 0xd, 0x0 <repeats 14 times>}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x0}, v2_int64 = {0xd08, 0x0}, uint128 = 0xd08}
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
- **Registers:**  `rax` was `0x7ff63de5b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff63de5b048` and is now `0x8639ef0`. `r8` was `0x864d470` and is now `0x867a670`. `r9` was `0x864d470` and is now `0x1405`. `r10` was `0xa970080` and is now `0x4`. `r11` was `0x7ff63de563f0` and is now `0x5ff9a0`. `rip` was `0x7ff63dad1529` and is now `0x7ff63dad152e`. The instruction is 5 bytes long (`e8 fb 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 75, line 125: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff63dad152e <main.main_Doors+35>:    call   0x7ff63dad499e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x85ed0c0          140431552            * rip    0x7ff63dad1533     <main.main_Doors+40>
  rbx 0x7ff63de63490     140695577179280      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x85ef6a0          140441248              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x85ef6a0`. `rdx` was `0x8639ef0` and is now `0x5ffe28`. `r8` was `0x867a670` and is now `0x85ed0c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff63dad152e` and is now `0x7ff63dad1533`. The instruction is 5 bytes long (`e8 6b 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 75, line 126: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff63dad1533 <main.main_Doors+40>:    call   0x7ff63dad3844 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff63dad1538     <main.main_Doors+45>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7b1480           8066176              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x33b800           3389440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x85ef6a0` and is now `0x7b1480`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x85ed0c0` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x0` and is now `0x33b800`. `rip` was `0x7ff63dad1533` and is now `0x7ff63dad1538`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 75, line 127: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff63dad1538 <main.main_Doors+45>:    jmp    0x7ff63dad14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff63dad14bd     <main.main_Next>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7b1480           8066176                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x33b800           3389440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff63dad1538` and is now `0x7ff63dad14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 75, line 101: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff63dad14bd <main.main_Next>:    call   0x7ff63dad3805 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14c2     <main.main_Next+5>
  rbx 0x7ff63de63490     140695577179280      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7b1480` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x33b800` and is now `0x246`. `rip` was `0x7ff63dad14bd` and is now `0x7ff63dad14c2`. The instruction is 5 bytes long (`e8 43 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 75, line 102: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff63dad14c2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14c4     <main.main_Next+7>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff63dad14c2` and is now `0x7ff63dad14c4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 75, line 103: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff63dad14c4 <main.main_Next+7>:    je     0x7ff63dad153a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14c6     <main.main_Next+9>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff63dad14c4` and is now `0x7ff63dad14c6`. The instruction is 2 bytes long (`74 74`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 75, line 104: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff63dad14c6 <main.main_Next+9>:    call   0x7ff63dad356b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14cb     <main.main_Next+14>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0x109              265                  * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff63dbeb084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff63dad14c6` and is now `0x7ff63dad14cb`. The instruction is 5 bytes long (`e8 a0 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 75, line 105: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff63dad14cb <main.main_Next+14>:    call   0x7ff63dad3635 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14d0     <main.main_Next+19>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_double = {0x408aaa8b, 0x0}, v16_int8 = {0x8b, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaa8b, 0x0}, uint128 = 0x408aaa8b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff63dad14cb` and is now `0x7ff63dad14d0`. The instruction is 5 bytes long (`e8 65 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 75, line 106: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff63dad14d0 <main.main_Next+19>:    lea    rcx,[rip+0x11cecd]        # 0x7ff63dbee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14d7     <main.main_Next+26>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff63dbee3a4     140695574602660        r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff63dbee3a4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff63dbee3a4`. `rip` was `0x7ff63dad14d0` and is now `0x7ff63dad14d7`. The instruction is 7 bytes long (`48 8d 0d cd ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 75, line 107: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff63dad14d7 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x317b0d]        # 0x7ff63dde8fec <Move_X>
(gdb) x/4xb 0x7ff63dde8fec
0x7ff63dde8fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14df     <main.main_Next+34>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff63dbee3a4     140695574602660        r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) x/4xb 0x7ff63dde8fec
0x7ff63dde8fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaaab, 0x0, 0x0, 0x0}, v2_double = {0x408aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaaab, 0x0}, uint128 = 0x408aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff63dde8fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 4.333333. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff63dad14d7` and is now `0x7ff63dad14df`. The instruction is 8 bytes long (`f3 0f 10 05 0d 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff63dde8fec`: `ab aa 8a 40`. The lowest byte stands first. Reading does not change them. As a float that is 4.333333.

#### Step 53 of 75, line 108: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff63dad14df <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x317b09]        # 0x7ff63dde8ff0 <Move_Y>
(gdb) x/4xb 0x7ff63dde8ff0
0x7ff63dde8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14e7     <main.main_Next+42>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff63dbee3a4     140695574602660        r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) x/4xb 0x7ff63dde8ff0
0x7ff63dde8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff63dde8ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff63dad14df` and is now `0x7ff63dad14e7`. The instruction is 8 bytes long (`f3 0f 10 0d 09 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff63dde8ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 54 of 75, line 109: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff63dad14e7 <main.main_Next+42>:    call   0x7ff63dad3b0a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14ec     <main.main_Next+47>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff63dbee3a4     140695574602660      * r10 0xaa98490          178881680              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff63dbeb084` and is now `0xaa98490`. `rip` was `0x7ff63dad14e7` and is now `0x7ff63dad14ec`. The instruction is 5 bytes long (`e8 1e 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 75, line 110: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff63dad14ec <main.main_Next+47>:    lea    rcx,[rip+0x11ceb1]        # 0x7ff63dbee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14f3     <main.main_Next+54>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff63dbee3a4     140695574602660        r10 0xaa98490          178881680              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff63dbee3a4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff63dad14ec` and is now `0x7ff63dad14f3`. The instruction is 7 bytes long (`48 8d 0d b1 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 75, line 111: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff63dad14f3 <main.main_Next+54>:    call   0x7ff63dad3b77 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14f8     <main.main_Next+59>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff63dbee3a4     140695574602660        r10 0xaa98490          178881680              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff63dad14f3` and is now `0x7ff63dad14f8`. The instruction is 5 bytes long (`e8 7f 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 75, line 112: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff63dad14f8 <main.main_Next+59>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad14fd     <main.main_Next+64>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xaa98490          178881680              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x3dbee3a4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff63dbee3a4` and is now `0x45`. `rip` was `0x7ff63dad14f8` and is now `0x7ff63dad14fd`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 75, line 113: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff63dad14fd <main.main_Next+64>:    call   0x7ff63dad1644 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1502     <main.main_Next+69>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xaa98490` and is now `0x7ff63dbeb084`. `rip` was `0x7ff63dad14fd` and is now `0x7ff63dad1502`. The instruction is 5 bytes long (`e8 42 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 75, line 114: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff63dad1502 <main.main_Next+69>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1504     <main.main_Next+71>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff63dad1502` and is now `0x7ff63dad1504`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 75, line 115: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff63dad1504 <main.main_Next+71>:    je     0x7ff63dad150b <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad150b     <main.main_Doors>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff63dad1504` and is now `0x7ff63dad150b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 75, line 118: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff63dad150b <main.main_Doors>:    call   0x7ff63dad1bf7 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1510     <main.main_Doors+5>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff63dad150b` and is now `0x7ff63dad1510`. The instruction is 5 bytes long (`e8 e7 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 75, line 119: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff63dad1510 <main.main_Doors+5>:    call   0x7ff63dad372f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1515     <main.main_Doors+10>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x45               69                     r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rip` was `0x7ff63dad1510` and is now `0x7ff63dad1515`. The instruction is 5 bytes long (`e8 1a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 75, line 120: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff63dad1515 <main.main_Doors+10>:    call   0x7ff63dad4952 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x85ed0c0          140431552            * rip    0x7ff63dad151a     <main.main_Doors+15>
  rbx 0x7ff63de63490     140695577179280      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x85ed180          140431744              r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_double = {0x3f80003c, 0xc2d155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xd1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_int64 = {0x3f80003c, 0xc2d155b800000000}, uint128 = 0xc2d155b800000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x85ed180`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x85ed0c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff63dad1515` and is now `0x7ff63dad151a`. The instruction is 5 bytes long (`e8 38 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 75, line 121: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff63dad151a <main.main_Doors+15>:    call   0x7ff63dad2d14 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x867a670          141010544            * rip    0x7ff63dad151f     <main.main_Doors+20>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff63dbeb084     140695574589572        cs     0x33               51
* rdx 0xaaff8c0          179304640              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x85ed180` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaaff8c0`. `r8` was `0x85ed0c0` and is now `0x867a670`. `rip` was `0x7ff63dad151a` and is now `0x7ff63dad151f`. The instruction is 5 bytes long (`e8 f5 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 75, line 122: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff63dad151f <main.main_Doors+20>:    call   0x7ff63dad5017 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff63de5b048     140695577145416      * r8  0x864d470          140825712            * rip    0x7ff63dad1524     <main.main_Doors+25>
  rbx 0x7ff63de63490     140695577179280      * r9  0x864d470          140825712            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xa970080          177668224              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff63de5b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaaff8c0` and is now `0x0`. `r8` was `0x867a670` and is now `0x864d470`. `r9` was `0x0` and is now `0x864d470`. `r10` was `0x7ff63dbeb084` and is now `0xa970080`. `rip` was `0x7ff63dad151f` and is now `0x7ff63dad1524`. The instruction is 5 bytes long (`e8 f3 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 75, line 123: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff63dad1524 <main.main_Doors+25>:    call   0x7ff63dad265d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff63de5b048     140695577145416        r8  0x864d470          140825712            * rip    0x7ff63dad1529     <main.main_Doors+30>
  rbx 0x7ff63de63490     140695577179280        r9  0x864d470          140825712              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xa970080          177668224              cs     0x33               51
* rdx 0x7ff63de5b048     140695577145416      * r11 0x7ff63de563f0     140695577125872        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff63de5b048`. `r11` was `0x0` and is now `0x7ff63de563f0`. `rip` was `0x7ff63dad1524` and is now `0x7ff63dad1529`. The instruction is 5 bytes long (`e8 34 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 75, line 124: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff63dad1529 <main.main_Doors+30>:    call   0x7ff63dad2d29 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x867a670          141010544            * rip    0x7ff63dad152e     <main.main_Doors+35>
  rbx 0x7ff63de63490     140695577179280      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x8639ef0          140746480            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x7ffd}, v2_double = {0xd08, 0x7ffd00000000}, v16_int8 = {0x8, 0xd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xd08, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000d08}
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
- **Registers:**  `rax` was `0x7ff63de5b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff63de5b048` and is now `0x8639ef0`. `r8` was `0x864d470` and is now `0x867a670`. `r9` was `0x864d470` and is now `0x1405`. `r10` was `0xa970080` and is now `0x4`. `r11` was `0x7ff63de563f0` and is now `0x5ff9a0`. `rip` was `0x7ff63dad1529` and is now `0x7ff63dad152e`. The instruction is 5 bytes long (`e8 fb 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 75, line 125: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff63dad152e <main.main_Doors+35>:    call   0x7ff63dad499e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x85da300          140354304            * rip    0x7ff63dad1533     <main.main_Doors+40>
  rbx 0x7ff63de63490     140695577179280      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x85dc8e0          140364000              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x85dc8e0`. `rdx` was `0x8639ef0` and is now `0x5ffe28`. `r8` was `0x867a670` and is now `0x85da300`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff63dad152e` and is now `0x7ff63dad1533`. The instruction is 5 bytes long (`e8 6b 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 75, line 126: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff63dad1533 <main.main_Doors+40>:    call   0x7ff63dad3844 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff63dad1538     <main.main_Doors+45>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7b1480           8066176              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x33b800           3389440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x717b, 0x1e98, 0xc803, 0x3ff6, 0x717b, 0x1e98, 0xc803, 0x3ff6}, v8_half = {0x717b, 0x1e98, 0xc803, 0x3ff6, 0x717b, 0x1e98, 0xc803, 0x3ff6}, v4_float = {0x1e98717b, 0x3ff6c803, 0x1e98717b, 0x3ff6c803}, v2_double = {0x3ff6c8031e98717b, 0x3ff6c8031e98717b}, v16_int8 = {0x7b, 0x71, 0x98, 0x1e, 0x3, 0xc8, 0xf6, 0x3f, 0x7b, 0x71, 0x98, 0x1e, 0x3, 0xc8, 0xf6, 0x3f}, v8_int16 = {0x717b, 0x1e98, 0xc803, 0x3ff6, 0x717b, 0x1e98, 0xc803, 0x3ff6}, v4_int32 = {0x1e98717b, 0x3ff6c803, 0x1e98717b, 0x3ff6c803}, v2_int64 = {0x3ff6c8031e98717b, 0x3ff6c8031e98717b}, uint128 = 0x3ff6c8031e98717b3ff6c8031e98717b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xcec0, 0xf36f, 0x321, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcec0, 0xf36f, 0x321, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf36fcec0, 0x3fbc0321, 0x0, 0x0}, v2_double = {0x3fbc0321f36fcec0, 0x0}, v16_int8 = {0xc0, 0xce, 0x6f, 0xf3, 0x21, 0x3, 0xbc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcec0, 0xf36f, 0x321, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf36fcec0, 0x3fbc0321, 0x0, 0x0}, v2_int64 = {0x3fbc0321f36fcec0, 0x0}, uint128 = 0x3fbc0321f36fcec0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x85dc8e0` and is now `0x7b1480`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x85da300` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x33b800`. `rip` was `0x7ff63dad1533` and is now `0x7ff63dad1538`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 75, line 127: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff63dad1538 <main.main_Doors+45>:    jmp    0x7ff63dad14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff63dad14bd     <main.main_Next>
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7b1480           8066176                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x33b800           3389440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff63dad1538` and is now `0x7ff63dad14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+180
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+182
(gdb) continue
```

#### Step 71 of 75, line 116: `call Use_Hand`

*use what is in front*

```text
(gdb) x/i $rip
=> 0x7ff63dad1506 <main.main_Next+73>:    call   0x7ff63dad1a53 <Use_Hand>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad150b     <main.main_Doors>
  rbx 0x7ff63de63490     140695577179280        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xaa99270          178885232            * r10 0x0                0                      cs     0x33               51
* rdx 0xaaa2308          178922248            * r11 0xaaa2500          178922752              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f80000, 0x0, 0x0, 0x0}, v2_double = {0x42f80000, 0x0}, v16_int8 = {0x0, 0x0, 0xf8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f80000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f80000, 0x0}, uint128 = 0x42f80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900022, 0x0, 0x0, 0x0}, v2_double = {0x42900022, 0x0}, v16_int8 = {0x22, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x22, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900022, 0x0, 0x0, 0x0}, v2_int64 = {0x42900022, 0x0}, uint128 = 0x42900022}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43e95548, 0x0, 0x0, 0x0}, v2_double = {0x43e95548, 0x0}, v16_int8 = {0x48, 0x55, 0xe9, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x5548, 0x43e9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43e95548, 0x0, 0x0, 0x0}, v2_int64 = {0x43e95548, 0x0}, uint128 = 0x43e95548}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44500000, 0x0, 0x0, 0x0}, v2_double = {0x44500000, 0x0}, v16_int8 = {0x0, 0x0, 0x50, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4450, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44500000, 0x0, 0x0, 0x0}, v2_int64 = {0x44500000, 0x0}, uint128 = 0x44500000}
```

- **What:** It calls a function that we did not write: `Use_Hand`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0xaa99270`. `rdx` was `0x44` and is now `0xaaa2308`. `r10` was `0x7ff63dbeb084` and is now `0x0`. `r11` was `0x5a` and is now `0xaaa2500`. `rip` was `0x7ff63dad1506` and is now `0x7ff63dad150b`. The instruction is 5 bytes long (`e8 48 05 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+116
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+234
(gdb) continue
```

#### Step 72 of 75, line 129: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff63dad153a <main.main_Close>:    call   0x7ff63dad3852 <Close_Screen>
(gdb) nexti
[Thread 25152.0x11e8 exited with code 0]
[Thread 25152.0x6220 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad153f     <main.main_Pop_Regi…
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff63dc04aa3     140695574694563        cs     0x33               51
* rdx 0x7ff63dc04aa3     140695574694563      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7b1480` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff63dc04aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x7e` and is now `0x7ff63dc04aa3`. `r11` was `0x33b800` and is now `0x246`. `rip` was `0x7ff63dad153a` and is now `0x7ff63dad153f`. The instruction is 5 bytes long (`e8 13 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 75, line 131: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff63dad153f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1541     <main.main_Pop_Regi…
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff63dc04aa3     140695574694563        cs     0x33               51
  rdx 0x7ff63dc04aa3     140695574694563        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff63de63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff63de63490
0x5ffe80:    0x0000000000000001    0x00007ff63dad10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff63dad153f` and is now `0x7ff63dad1541`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 75, line 132: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff63dad1541 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad1545     <main.main_Pop_Regi…
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff63dc04aa3     140695574694563        cs     0x33               51
  rdx 0x7ff63dc04aa3     140695574694563        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff63dad10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff63dbe8180    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff63dad1541` and is now `0x7ff63dad1545`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 75 of 75, line 133: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff63dad1545 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63dad10c9     <__tmainCRTStartup+…
  rbx 0x7ff63de63490     140695577179280        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff63dc04aa3     140695574694563        cs     0x33               51
  rdx 0x7ff63dc04aa3     140695574694563        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778cd0           7834832                es     0x2b               43
  rbp 0x7ff63de63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x778860           7833696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff63dbe8180
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff63dad10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff63dad1545` and is now `0x7ff63dad10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 ad 3d f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 38 to 75 of the 75 steps of `doors`.** You find all of them in the extra book [62-doors.pdf](../textbook/steps/62-doors.pdf).

---

## More Programs

The extra book [62-doors.pdf](../textbook/steps/62-doors.pdf) shows the steps of the other programs of this chapter, too: `broken` (73), `finder` (126), `fixed` (75), `open` (84), `remote` (146), `warning` (98).

[Back to Week 89](WEEK089.md)
