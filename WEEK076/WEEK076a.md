# Week 76a: Every Line and Every Step in GDB

This is the second notebook of [Week 76](WEEK076.md), *Projection: What Is Behind Us, a Cube and the Graphics Card*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 75a](../WEEK075/WEEK075a.md) has stopped. There you also find the source code of `cube`, and the way into `gdb`.

#### Step 40 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0xc                12                     cs     0x33               51
  rdx 0x7ff70ebbb011     140699080830993        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held 12 (in hex `0xc`). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xc` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981      * r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43720000, 0x0, 0x0, 0x0}, v2_double = {0x43720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43720000, 0x0, 0x0, 0x0}, v2_int64 = {0x43720000, 0x0}, uint128 = 0x43720000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21d718e, 0x0, 0x0, 0x0}, v2_double = {0xc21d718e, 0x0}, v16_int8 = {0x8e, 0x71, 0x1d, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21d718e, 0x0, 0x0, 0x0}, v2_int64 = {0xc21d718e, 0x0}, uint128 = 0xc21d718e}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb005` and is now `0xff`. `rdx` was `0x7ff70ebbb011` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r9` was `0x7ff70ee2b098` and is now `0xabef9b0`. `r10` was `0xc` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb065`. The processor calculates 0x7ff70ebbb065 + 2 = 0x7ff70ebbb067 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb065` and is now `0x7ff70ebbb067`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                   * r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `r13` was `0xc` and is now `0xb`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb067
0x7ff70ebbb067 <Cube_Edges+2>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb067
0x7ff70ebbb067 <Cube_Edges+2>:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb067`. That is the address: `0x7ff70ebbb067`. That is the place that we call `Cube_Edges+2`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x1`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb067` (`Cube_Edges+2`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 46 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb068
0x7ff70ebbb068 <Cube_Edges+3>:    0x02
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x2                2                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb068
0x7ff70ebbb068 <Cube_Edges+3>:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb067`. It calculates `r12+0x1` and gets `0x7ff70ebbb068`. That is the place that we call `Cube_Edges+3`. It takes the small number `2` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x2`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb068` (`Cube_Edges+3`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x18               24                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `r10d`.
- **Registers:**  `r10` was `0x2` and is now `0x18`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb011     140699080830993        r10 0x18               24                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 12 (in hex `0xc`). The result `0x7ff70ebbb011` goes into `rcx`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb011`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb011     140699080830993        r10 0x18               24                     cs     0x33               51
* rdx 0x7ff70ebbb01d     140699080831005        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 24 (in hex `0x18`). The result `0x7ff70ebbb01d` goes into `rdx`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb01d`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb011     140699080830993        r10 0x18               24                     cs     0x33               51
  rdx 0x7ff70ebbb01d     140699080831005        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb067     140699080831079        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43710000, 0x0, 0x0, 0x0}, v2_double = {0x43710000, 0x0}, v16_int8 = {0x0, 0x0, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43710000, 0x0, 0x0, 0x0}, v2_int64 = {0x43710000, 0x0}, uint128 = 0x43710000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_double = {0xc21c3fee, 0x0}, v16_int8 = {0xee, 0x3f, 0x1c, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_int64 = {0xc21c3fee, 0x0}, uint128 = 0xc21c3fee}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb011` and is now `0xff`. `rdx` was `0x7ff70ebbb01d` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x18` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xb                11                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb067`. The processor calculates 0x7ff70ebbb067 + 2 = 0x7ff70ebbb069 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb067` and is now `0x7ff70ebbb069`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                   * r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r13` was `0xb` and is now `0xa`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb069
0x7ff70ebbb069 <Cube_Edges+4>:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb069
0x7ff70ebbb069 <Cube_Edges+4>:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb069`. That is the address: `0x7ff70ebbb069`. That is the place that we call `Cube_Edges+4`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x2`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb069` (`Cube_Edges+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb06a
0x7ff70ebbb06a <Cube_Edges+5>:    0x03
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x3                3                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06a
0x7ff70ebbb06a <Cube_Edges+5>:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb069`. It calculates `r12+0x1` and gets `0x7ff70ebbb06a`. That is the place that we call `Cube_Edges+5`. It takes the small number `3` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x3`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06a` (`Cube_Edges+5`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x24               36                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `r10d`.
- **Registers:**  `r10` was `0x3` and is now `0x24`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb01d     140699080831005        r10 0x24               36                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 24 (in hex `0x18`). The result `0x7ff70ebbb01d` goes into `rcx`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb01d`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb01d     140699080831005        r10 0x24               36                     cs     0x33               51
* rdx 0x7ff70ebbb029     140699080831017        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 36 (in hex `0x24`). The result `0x7ff70ebbb029` goes into `rdx`. This is the address of `Cube_Corners+36`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb029`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb01d     140699080831005        r10 0x24               36                     cs     0x33               51
  rdx 0x7ff70ebbb029     140699080831017        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb069     140699080831081        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c8000, 0x0, 0x0, 0x0}, v2_double = {0x439c8000, 0x0}, v16_int8 = {0x0, 0x80, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c8000, 0x0, 0x0, 0x0}, v2_int64 = {0x439c8000, 0x0}, uint128 = 0x439c8000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_double = {0x3f879ff3, 0x0}, v16_int8 = {0xf3, 0x9f, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f879ff3, 0x0}, uint128 = 0x3f879ff3}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437163ab, 0x0, 0x0, 0x0}, v2_double = {0x437163ab, 0x0}, v16_int8 = {0xab, 0x63, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437163ab, 0x0, 0x0, 0x0}, v2_int64 = {0x437163ab, 0x0}, uint128 = 0x437163ab}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc29286ca, 0x0, 0x0, 0x0}, v2_double = {0xc29286ca, 0x0}, v16_int8 = {0xca, 0x86, 0x92, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc29286ca, 0x0, 0x0, 0x0}, v2_int64 = {0xc29286ca, 0x0}, uint128 = 0xc29286ca}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb01d` and is now `0xff`. `rdx` was `0x7ff70ebbb029` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x24` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0xa                10                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb069`. The processor calculates 0x7ff70ebbb069 + 2 = 0x7ff70ebbb06b and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb069` and is now `0x7ff70ebbb06b`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r13` was `0xa` and is now `0x9`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb06b
0x7ff70ebbb06b <Cube_Edges+6>:    0x03
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06b
0x7ff70ebbb06b <Cube_Edges+6>:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06b`. That is the address: `0x7ff70ebbb06b`. That is the place that we call `Cube_Edges+6`. It takes the small number `3` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x3`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06b` (`Cube_Edges+6`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 68 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x24               36                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `eax`.
- **Registers:**  `rax` was `0x3` and is now `0x24`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb06c
0x7ff70ebbb06c <Cube_Edges+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x0                0                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06c
0x7ff70ebbb06c <Cube_Edges+7>:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06b`. It calculates `r12+0x1` and gets `0x7ff70ebbb06c`. That is the place that we call `Cube_Edges+7`. It takes the small number `0` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x0`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06c` (`Cube_Edges+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 70 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x0                0                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `r10d`.
- **Registers:**  `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb029     140699080831017        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 36 (in hex `0x24`). The result `0x7ff70ebbb029` goes into `rcx`. This is the address of `Cube_Corners+36`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb029`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x24               36                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb029     140699080831017        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff70ebbb005     140699080830981        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds `0`. The result `0x7ff70ebbb005` goes into `rdx`. This is the address of `Cube_Corners`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb005`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x24               36                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb029     140699080831017        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff70ebbb005     140699080830981        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06b     140699080831083        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439d0000, 0x0, 0x0, 0x0}, v2_double = {0x439d0000, 0x0}, v16_int8 = {0x0, 0x0, 0x9d, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x439d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439d0000, 0x0, 0x0, 0x0}, v2_int64 = {0x439d0000, 0x0}, uint128 = 0x439d0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc4e1be, 0x0, 0x0, 0x0}, v2_double = {0x3fc4e1be, 0x0}, v16_int8 = {0xbe, 0xe1, 0xc4, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe1be, 0x3fc4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc4e1be, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc4e1be, 0x0}, uint128 = 0x3fc4e1be}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c5834, 0x0, 0x0, 0x0}, v2_double = {0x439c5834, 0x0}, v16_int8 = {0x34, 0x58, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x5834, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c5834, 0x0, 0x0, 0x0}, v2_int64 = {0x439c5834, 0x0}, uint128 = 0x439c5834}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2931f9a, 0x0, 0x0, 0x0}, v2_double = {0xc2931f9a, 0x0}, v16_int8 = {0x9a, 0x1f, 0x93, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x1f9a, 0xc293, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2931f9a, 0x0, 0x0, 0x0}, v2_int64 = {0xc2931f9a, 0x0}, uint128 = 0xc2931f9a}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x24` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb029` and is now `0xff`. `rdx` was `0x7ff70ebbb005` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x0` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x9                9                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb06b`. The processor calculates 0x7ff70ebbb06b + 2 = 0x7ff70ebbb06d and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb06b` and is now `0x7ff70ebbb06d`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r13` was `0x9` and is now `0x8`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb06d
0x7ff70ebbb06d <Cube_Edges+8>:    0x04
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06d
0x7ff70ebbb06d <Cube_Edges+8>:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06d`. That is the address: `0x7ff70ebbb06d`. That is the place that we call `Cube_Edges+8`. It takes the small number `4` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x4`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06d` (`Cube_Edges+8`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 79 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x30               48                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `eax`.
- **Registers:**  `rax` was `0x4` and is now `0x30`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb06e
0x7ff70ebbb06e <Cube_Edges+9>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x5                5                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06e
0x7ff70ebbb06e <Cube_Edges+9>:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06d`. It calculates `r12+0x1` and gets `0x7ff70ebbb06e`. That is the place that we call `Cube_Edges+9`. It takes the small number `5` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x5`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06e` (`Cube_Edges+9`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 81 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `r10d`.
- **Registers:**  `r10` was `0x5` and is now `0x3c`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb035     140699080831029        r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 48 (in hex `0x30`). The result `0x7ff70ebbb035` goes into `rcx`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb035`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb035     140699080831029        r10 0x3c               60                     cs     0x33               51
* rdx 0x7ff70ebbb041     140699080831041        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 60 (in hex `0x3c`). The result `0x7ff70ebbb041` goes into `rdx`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb041`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x30               48                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb035     140699080831029        r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ebbb041     140699080831041        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06d     140699080831085        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fecbbc5, 0x0, 0x0, 0x0}, v2_double = {0x3fecbbc5, 0x0}, v16_int8 = {0xc5, 0xbb, 0xec, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xbbc5, 0x3fec, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fecbbc5, 0x0, 0x0, 0x0}, v2_int64 = {0x3fecbbc5, 0x0}, uint128 = 0x3fecbbc5}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x432241b1, 0x0, 0x0, 0x0}, v2_double = {0x432241b1, 0x0}, v16_int8 = {0xb1, 0x41, 0x22, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x41b1, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x432241b1, 0x0, 0x0, 0x0}, v2_int64 = {0x432241b1, 0x0}, uint128 = 0x432241b1}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425a6f00, 0x0, 0x0, 0x0}, v2_double = {0x425a6f00, 0x0}, v16_int8 = {0x0, 0x6f, 0x5a, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425a6f00, 0x0, 0x0, 0x0}, v2_int64 = {0x425a6f00, 0x0}, uint128 = 0x425a6f00}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb035` and is now `0xff`. `rdx` was `0x7ff70ebbb041` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x3c` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x8                8                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb06d`. The processor calculates 0x7ff70ebbb06d + 2 = 0x7ff70ebbb06f and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb06d` and is now `0x7ff70ebbb06f`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r13` was `0x8` and is now `0x7`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb06f
0x7ff70ebbb06f <Cube_Edges+10>:    0x05
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb06f
0x7ff70ebbb06f <Cube_Edges+10>:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06f`. That is the address: `0x7ff70ebbb06f`. That is the place that we call `Cube_Edges+10`. It takes the small number `5` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x5`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb06f` (`Cube_Edges+10`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 90 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x3c               60                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x3c`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb070
0x7ff70ebbb070 <Cube_Edges+11>:    0x06
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x6                6                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb070
0x7ff70ebbb070 <Cube_Edges+11>:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb06f`. It calculates `r12+0x1` and gets `0x7ff70ebbb070`. That is the place that we call `Cube_Edges+11`. It takes the small number `6` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x6`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb070` (`Cube_Edges+11`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 92 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `r10d`.
- **Registers:**  `r10` was `0x6` and is now `0x48`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb041     140699080831041        r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 60 (in hex `0x3c`). The result `0x7ff70ebbb041` goes into `rcx`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb041`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb041     140699080831041        r10 0x48               72                     cs     0x33               51
* rdx 0x7ff70ebbb04d     140699080831053        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 72 (in hex `0x48`). The result `0x7ff70ebbb04d` goes into `rdx`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb04d`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb041     140699080831041        r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ebbb04d     140699080831053        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb06f     140699080831087        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43060000, 0x0, 0x0, 0x0}, v2_double = {0x43060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43060000, 0x0, 0x0, 0x0}, v2_int64 = {0x43060000, 0x0}, uint128 = 0x43060000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f996a55, 0x0, 0x0, 0x0}, v2_double = {0x3f996a55, 0x0}, v16_int8 = {0x55, 0x6a, 0x99, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6a55, 0x3f99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f996a55, 0x0, 0x0, 0x0}, v2_int64 = {0x3f996a55, 0x0}, uint128 = 0x3f996a55}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43068c78, 0x0, 0x0, 0x0}, v2_double = {0x43068c78, 0x0}, v16_int8 = {0x78, 0x8c, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8c78, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43068c78, 0x0, 0x0, 0x0}, v2_int64 = {0x43068c78, 0x0}, uint128 = 0x43068c78}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_double = {0x425ba0a0, 0x0}, v16_int8 = {0xa0, 0xa0, 0x5b, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xa0a0, 0x425b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425ba0a0, 0x0, 0x0, 0x0}, v2_int64 = {0x425ba0a0, 0x0}, uint128 = 0x425ba0a0}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3c` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb041` and is now `0xff`. `rdx` was `0x7ff70ebbb04d` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x48` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x216              [ PF AF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7                7                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb06f`. The processor calculates 0x7ff70ebbb06f + 2 = 0x7ff70ebbb071 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb06f` and is now `0x7ff70ebbb071`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r13` was `0x7` and is now `0x6`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb071
0x7ff70ebbb071 <Cube_Edges+12>:    0x06
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb071
0x7ff70ebbb071 <Cube_Edges+12>:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb071`. That is the address: `0x7ff70ebbb071`. That is the place that we call `Cube_Edges+12`. It takes the small number `6` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x6`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb071` (`Cube_Edges+12`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 101 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x48               72                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `eax`.
- **Registers:**  `rax` was `0x6` and is now `0x48`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb072
0x7ff70ebbb072 <Cube_Edges+13>:    0x07
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x7                7                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb072
0x7ff70ebbb072 <Cube_Edges+13>:    0x07
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb071`. It calculates `r12+0x1` and gets `0x7ff70ebbb072`. That is the place that we call `Cube_Edges+13`. It takes the small number `7` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `7`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x7`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb072` (`Cube_Edges+13`): `07`. The lowest byte stands first. Reading does not change them.

#### Step 103 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
  rcx 0xff               255                  * r10 0x54               84                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 7 × 12 = 84. The result goes into `r10d`.
- **Registers:**  `r10` was `0x7` and is now `0x54`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
* rcx 0x7ff70ebbb04d     140699080831053        r10 0x54               84                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 72 (in hex `0x48`). The result `0x7ff70ebbb04d` goes into `rcx`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb04d`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x48               72                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb04d     140699080831053        r10 0x54               84                     cs     0x33               51
* rdx 0x7ff70ebbb059     140699080831065        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 84 (in hex `0x54`). The result `0x7ff70ebbb059` goes into `rdx`. This is the address of `Cube_Corners+84`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb059`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x48               72                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb04d     140699080831053        r10 0x54               84                     cs     0x33               51
  rdx 0x7ff70ebbb059     140699080831065        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb071     140699080831089        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe90f, 0x0}, v16_int8 = {0xf, 0xe9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe90f, 0x0}, uint128 = 0xbf7fe90f}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43220000, 0x0, 0x0, 0x0}, v2_double = {0x43220000, 0x0}, v16_int8 = {0x0, 0x0, 0x22, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4322, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43220000, 0x0, 0x0, 0x0}, v2_int64 = {0x43220000, 0x0}, uint128 = 0x43220000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_double = {0xbf7fec56, 0x0}, v16_int8 = {0x56, 0xec, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xec56, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fec56, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fec56, 0x0}, uint128 = 0xbf7fec56}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f98f213, 0x0, 0x0, 0x0}, v2_double = {0x3f98f213, 0x0}, v16_int8 = {0x13, 0xf2, 0x98, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf213, 0x3f98, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f98f213, 0x0, 0x0, 0x0}, v2_int64 = {0x3f98f213, 0x0}, uint128 = 0x3f98f213}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4306647a, 0x0, 0x0, 0x0}, v2_double = {0x4306647a, 0x0}, v16_int8 = {0x7a, 0x64, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x647a, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4306647a, 0x0, 0x0, 0x0}, v2_int64 = {0x4306647a, 0x0}, uint128 = 0x4306647a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a5a5f6, 0x0, 0x0, 0x0}, v2_double = {0x41a5a5f6, 0x0}, v16_int8 = {0xf6, 0xa5, 0xa5, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0xa5f6, 0x41a5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a5a5f6, 0x0, 0x0, 0x0}, v2_int64 = {0x41a5a5f6, 0x0}, uint128 = 0x41a5a5f6}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x48` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb04d` and is now `0xff`. `rdx` was `0x7ff70ebbb059` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x54` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb071`. The processor calculates 0x7ff70ebbb071 + 2 = 0x7ff70ebbb073 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb071` and is now `0x7ff70ebbb073`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r13` was `0x6` and is now `0x5`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb073
0x7ff70ebbb073 <Cube_Edges+14>:    0x07
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb073
0x7ff70ebbb073 <Cube_Edges+14>:    0x07
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb073`. That is the address: `0x7ff70ebbb073`. That is the place that we call `Cube_Edges+14`. It takes the small number `7` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `7`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x7`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb073` (`Cube_Edges+14`): `07`. The lowest byte stands first. Reading does not change them.

#### Step 112 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x54               84                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 7 × 12 = 84. The result goes into `eax`.
- **Registers:**  `rax` was `0x7` and is now `0x54`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb074
0x7ff70ebbb074 <Cube_Edges+15>:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                  * r10 0x4                4                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb074
0x7ff70ebbb074 <Cube_Edges+15>:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb073`. It calculates `r12+0x1` and gets `0x7ff70ebbb074`. That is the place that we call `Cube_Edges+15`. It takes the small number `4` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x4`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb074` (`Cube_Edges+15`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 114 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `r10d`.
- **Registers:**  `r10` was `0x4` and is now `0x30`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb059     140699080831065        r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 84 (in hex `0x54`). The result `0x7ff70ebbb059` goes into `rcx`. This is the address of `Cube_Corners+84`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb059`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x54               84                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb059     140699080831065        r10 0x30               48                     cs     0x33               51
* rdx 0x7ff70ebbb035     140699080831029        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 48 (in hex `0x30`). The result `0x7ff70ebbb035` goes into `rdx`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb035`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x54               84                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb059     140699080831065        r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ebbb035     140699080831029        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb073     140699080831091        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe5c8, 0x0}, v16_int8 = {0xc8, 0xe5, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe5c8, 0x0}, uint128 = 0xbf7fe5c8}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe90f, 0x0}, v16_int8 = {0xf, 0xe9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe90f, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe90f, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe90f, 0x0}, uint128 = 0xbf7fe90f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3feb9de6, 0x0, 0x0, 0x0}, v2_double = {0x3feb9de6, 0x0}, v16_int8 = {0xe6, 0x9d, 0xeb, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9de6, 0x3feb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3feb9de6, 0x0, 0x0, 0x0}, v2_int64 = {0x3feb9de6, 0x0}, uint128 = 0x3feb9de6}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4321e29f, 0x0, 0x0, 0x0}, v2_double = {0x4321e29f, 0x0}, v16_int8 = {0x9f, 0xe2, 0x21, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xe29f, 0x4321, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4321e29f, 0x0, 0x0, 0x0}, v2_int64 = {0x4321e29f, 0x0}, uint128 = 0x4321e29f}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a342b4, 0x0, 0x0, 0x0}, v2_double = {0x41a342b4, 0x0}, v16_int8 = {0xb4, 0x42, 0xa3, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x42b4, 0x41a3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a342b4, 0x0, 0x0, 0x0}, v2_int64 = {0x41a342b4, 0x0}, uint128 = 0x41a342b4}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x54` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb059` and is now `0xff`. `rdx` was `0x7ff70ebbb035` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x30` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb073`. The processor calculates 0x7ff70ebbb073 + 2 = 0x7ff70ebbb075 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb073` and is now `0x7ff70ebbb075`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r13` was `0x5` and is now `0x4`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb075
0x7ff70ebbb075 <Cube_Edges+16>:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb075
0x7ff70ebbb075 <Cube_Edges+16>:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb075`. That is the address: `0x7ff70ebbb075`. That is the place that we call `Cube_Edges+16`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x0`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb075` (`Cube_Edges+16`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 123 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb076
0x7ff70ebbb076 <Cube_Edges+17>:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x4                4                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb076
0x7ff70ebbb076 <Cube_Edges+17>:    0x04
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb075`. It calculates `r12+0x1` and gets `0x7ff70ebbb076`. That is the place that we call `Cube_Edges+17`. It takes the small number `4` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x4`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb076` (`Cube_Edges+17`): `04`. The lowest byte stands first. Reading does not change them.

#### Step 125 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 4 × 12 = 48. The result goes into `r10d`.
- **Registers:**  `r10` was `0x4` and is now `0x30`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb005     140699080830981        r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds `0`. The result `0x7ff70ebbb005` goes into `rcx`. This is the address of `Cube_Corners`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb005`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x30               48                     cs     0x33               51
* rdx 0x7ff70ebbb035     140699080831029        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 48 (in hex `0x30`). The result `0x7ff70ebbb035` goes into `rdx`. This is the address of `Cube_Corners+48`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb035`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x30               48                     cs     0x33               51
  rdx 0x7ff70ebbb035     140699080831029        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb075     140699080831093        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe5c8, 0x0}, v16_int8 = {0xc8, 0xe5, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe5c8, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe5c8, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe5c8, 0x0}, uint128 = 0xbf7fe5c8}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb005` and is now `0xff`. `rdx` was `0x7ff70ebbb035` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x30` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 130 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb075`. The processor calculates 0x7ff70ebbb075 + 2 = 0x7ff70ebbb077 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb075` and is now `0x7ff70ebbb077`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r13` was `0x4` and is now `0x3`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb077
0x7ff70ebbb077 <Cube_Edges+18>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb077
0x7ff70ebbb077 <Cube_Edges+18>:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb077`. That is the address: `0x7ff70ebbb077`. That is the place that we call `Cube_Edges+18`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x1`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb077` (`Cube_Edges+18`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 134 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb078
0x7ff70ebbb078 <Cube_Edges+19>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x5                5                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb078
0x7ff70ebbb078 <Cube_Edges+19>:    0x05
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb077`. It calculates `r12+0x1` and gets `0x7ff70ebbb078`. That is the place that we call `Cube_Edges+19`. It takes the small number `5` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x5`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb078` (`Cube_Edges+19`): `05`. The lowest byte stands first. Reading does not change them.

#### Step 136 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 5 × 12 = 60. The result goes into `r10d`.
- **Registers:**  `r10` was `0x5` and is now `0x3c`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb011     140699080830993        r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 12 (in hex `0xc`). The result `0x7ff70ebbb011` goes into `rcx`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb011`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb011     140699080830993        r10 0x3c               60                     cs     0x33               51
* rdx 0x7ff70ebbb041     140699080831041        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 60 (in hex `0x3c`). The result `0x7ff70ebbb041` goes into `rdx`. This is the address of `Cube_Corners+60`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb041`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb011     140699080830993        r10 0x3c               60                     cs     0x33               51
  rdx 0x7ff70ebbb041     140699080831041        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 341, line 93: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff70eaa46ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff70ee2b048     140699083386952      * r8  0xabef9b0          180287920            * rip    0x7ff70eaa1487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0xac75e80          180838016              cs     0x33               51
* rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb077     140699080831095        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_double = {0xbf7fdf3a, 0x0}, v16_int8 = {0x3a, 0xdf, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xdf3a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fdf3a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fdf3a, 0x0}, uint128 = 0xbf7fdf3a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_double = {0xbf7fe281, 0x0}, v16_int8 = {0x81, 0xe2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xe281, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fe281, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fe281, 0x0}, uint128 = 0xbf7fe281}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x425a6f00, 0x0, 0x0, 0x0}, v2_double = {0x425a6f00, 0x0}, v16_int8 = {0x0, 0x6f, 0x5a, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6f00, 0x425a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x425a6f00, 0x0, 0x0, 0x0}, v2_int64 = {0x425a6f00, 0x0}, uint128 = 0x425a6f00}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x7ff70ee2b048`. `rcx` was `0x7ff70ebbb011` and is now `0xff`. `rdx` was `0x7ff70ebbb041` and is now `0x7ff70ee2b048`. `r8` was `0xff88ff39` and is now `0xabef9b0`. `r10` was `0x3c` and is now `0xac75e80`. `rip` was `0x7ff70eaa1482` and is now `0x7ff70eaa1487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 141 of 341, line 94: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r12` held `0x7ff70ebbb077`. The processor calculates 0x7ff70ebbb077 + 2 = 0x7ff70ebbb079 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff70ebbb077` and is now `0x7ff70ebbb079`. `rip` was `0x7ff70eaa1487` and is now `0x7ff70eaa148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 341, line 95: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x7ff70eaa148b` and is now `0x7ff70eaa148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 341, line 96: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff70eaa148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee2b048     140699083386952        r8  0xabef9b0          180287920            * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff70eaa148e` and is now `0x7ff70eaa1462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb079
0x7ff70ebbb079 <Cube_Edges+20>:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0xabef9b0          180287920            * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb079
0x7ff70ebbb079 <Cube_Edges+20>:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb079`. That is the address: `0x7ff70ebbb079`. That is the place that we call `Cube_Edges+20`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x7ff70ee2b048` and is now `0x2`. `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb079` (`Cube_Edges+20`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 145 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0xac75e80          180838016              cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb07a
0x7ff70ebbb07a <Cube_Edges+21>:    0x06
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x6                6                      cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb07a
0x7ff70ebbb07a <Cube_Edges+21>:    0x06
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb079`. It calculates `r12+0x1` and gets `0x7ff70ebbb07a`. That is the place that we call `Cube_Edges+21`. It takes the small number `6` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `6`.
- **Registers:**  `r10` was `0xac75e80` and is now `0x6`. `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb07a` (`Cube_Edges+21`): `06`. The lowest byte stands first. Reading does not change them.

#### Step 147 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 6 × 12 = 72. The result goes into `r10d`.
- **Registers:**  `r10` was `0x6` and is now `0x48`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb01d     140699080831005        r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ee2b048     140699083386952        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds 24 (in hex `0x18`). The result `0x7ff70ebbb01d` goes into `rcx`. This is the address of `Cube_Corners+24`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff70ebbb01d`. `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0xabef9b0          180287920            * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb01d     140699080831005        r10 0x48               72                     cs     0x33               51
* rdx 0x7ff70ebbb04d     140699080831053        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 72 (in hex `0x48`). The result `0x7ff70ebbb04d` goes into `rdx`. This is the address of `Cube_Corners+72`.
- **Registers:**  `rdx` was `0x7ff70ee2b048` and is now `0x7ff70ebbb04d`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 341, line 92: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff70eaa147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0xff88ff39         4287168313           * rip    0x7ff70eaa1482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0xabef9b0          180287920              eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb01d     140699080831005        r10 0x48               72                     cs     0x33               51
  rdx 0x7ff70ebbb04d     140699080831053        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb079     140699080831097        ds     0x2b               43
  rdi 0x2d               45                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xabef9b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xabef9b0` and is now `0xff88ff39`. `rip` was `0x7ff70eaa147c` and is now `0x7ff70eaa1482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `house.asm`: the source code

```nasm
;
; FILE: house.asm
;
; DESCRIPTION:
; Solution: a house made of 10 corners and 17 edges.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
House_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
  dd        -50.0, 0.0, 90.0                                    ; corner 8, end of the roof
  dd        50.0, 0.0, 90.0                                     ; corner 9, end of the roof
House_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
  db        8, 9, 4, 8, 7, 8, 5, 9, 6, 9                        ; the roof
Turn_Speed:
  dd        30.0                                                ; degrees in one second
Away:
  dd        -220.0                                              ; the eye is behind the middle
High:
  dd        90.0                                                ; height of the eye
Down:
  dd        -20.0                                               ; it looks down a little

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rcx  address of the corners
; @param   rdx  address of the edges
; @param   r8d  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corners
  mov       r12, rdx                                            ; keep the edges
  mov       r13d, r8d                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rcx, [rbx+rax]                                      ; address of the first corner
  lea       rdx, [rbx+r10]                                      ; address of the second corner
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks around a house.
;
; @details Only the two tables are new.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Down]                                         ; load the tilt
  mov       [Eye_Tilt], eax                                     ; the eye looks down
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Turn_Speed]                                  ; degrees in this time
  addss     xmm0, [Eye_Angle]                                   ; add the old angle
  movss     [Eye_Angle], xmm0                                   ; store it
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye], xmm0                                         ; X of the eye
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye+4], xmm0                                       ; Y of the eye
  call      Set_View                                            ; make the three arrows
  lea       rcx, [House_Corners]                                ; load the corners
  lea       rdx, [House_Edges]                                  ; load the edges
  mov       r8d, 17                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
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

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`           | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`             | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Cosine`                   | `Cosine` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Edge`                | `Draw_Edge` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                      | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Tilt`                 | `Eye_Tilt` is not in this file. The linker finds it in a library. |
| 22       | `extern Next_Picture`             | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`              | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Set_View`                 | `Set_View` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`             | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Sine`                     | `Sine` is not in this file. The linker finds it in another file. |
| 27       | `extern Step`                     | `Step` is not in this file. The linker finds it in a library. |
| 29       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                          | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "House", 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `House_Corners:`                  | A name for the memory that follows. In the code, `House_Corners` is the address of its first byte, and `[House_Corners]` is what lies there. |
| 39       | `dd -50.0, -50.0, -50.0`          | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 50.0, -50.0, -50.0`           | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 50.0, 50.0, -50.0`            | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `dd -50.0, 50.0, -50.0`           | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 43       | `dd -50.0, -50.0, 50.0`           | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 44       | `dd 50.0, -50.0, 50.0`            | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 45       | `dd 50.0, 50.0, 50.0`             | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 46       | `dd -50.0, 50.0, 50.0`            | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `dd -50.0, 0.0, 90.0`             | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 48       | `dd 50.0, 0.0, 90.0`              | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `House_Edges:`                    | A name for the memory that follows. In the code, `House_Edges` is the address of its first byte, and `[House_Edges]` is what lies there. |
| 50       | `db 0, 1, 1, 2, 2, 3, 3, 0`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 51       | `db 4, 5, 5, 6, 6, 7, 7, 4`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 52       | `db 0, 4, 1, 5, 2, 6, 3, 7`       | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 53       | `db 8, 9, 4, 8, 7, 8, 5, 9, 6, 9` | It writes 10 numbers into memory. `db` means 1 byte for each number. |
| 54       | `Turn_Speed:`                     | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 55       | `dd 30.0`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 56       | `Away:`                           | A name for the memory that follows. In the code, `Away` is the address of its first byte, and `[Away]` is what lies there. |
| 57       | `dd -220.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 58       | `High:`                           | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 59       | `dd 90.0`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Down:`                           | A name for the memory that follows. In the code, `Down` is the address of its first byte, and `[Down]` is what lies there. |
| 61       | `dd -20.0`                        | It writes a number into memory. `dd` means 4 bytes for each number. |
| 67       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 79       | `Draw_Edges:`                     | The function `Draw_Edges` begins here. What it does: Draws a body made of edges. |
| 80       | `.Draw_Edges_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Push_Registers`. |
| 81       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r12`                        | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r13`                        | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `sub rsp, 32`                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 85       | `mov rbx, rcx`                    | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 86       | `mov r12, rdx`                    | It copies the number in `rdx` into `r12`. `rdx` keeps its number, the old number in `r12` is gone. No flag changes. |
| 87       | `mov r13d, r8d`                   | It copies the number in `r8d` into `r13d`. `r8d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 88       | `.Draw_Edges_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Next`. |
| 89       | `movzx eax, byte [r12]`           | It copies the number in memory at the address in `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 90       | `imul eax, eax, 12`               | It multiplies the number in `eax` by 12 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 91       | `movzx r10d, byte [r12+1]`        | It copies the number in memory at the address in `r12` plus 1 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 92       | `imul r10d, r10d, 12`             | It multiplies the number in `r10d` by 12 and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 93       | `lea rcx, [rbx+rax]`              | It works out the address in `rbx` plus `rax` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 94       | `lea rdx, [rbx+r10]`              | It works out the address in `rbx` plus `r10` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `mov r8d, GREEN`                  | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 96       | `call Draw_Edge`                  | It calls the function `Draw_Edge`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edge`. When `Draw_Edge` is done, its `ret` comes back to the next line. What `Draw_Edge` does: Draws a line between two places. |
| 97       | `add r12, 2`                      | It adds the number 2 to `r12` (8 bytes). The sum stays in `r12`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 98       | `dec r13d`                        | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 99       | `jnz .Draw_Edges_Next`            | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_Edges_Next`. If no, it simply goes on with the next line. |
| 100      | `.Draw_Edges_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Pop_Registers`. |
| 101      | `add rsp, 32`                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 102      | `pop r13`                         | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `pop r12`                         | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 115      | `main:`                           | The function `main` begins here. What it does: Walks around a house. |
| 116      | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 117      | `sub rsp, 56`                     | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 118      | `lea rcx, [Title]`                | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 119      | `call Open_Screen`                | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 120      | `mov eax, [High]`                 | It goes to the memory at the place that is called `High`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 121      | `mov [Eye+8], eax`                | It copies the number in `eax` into the memory at the address of `Eye` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 122      | `mov eax, [Down]`                 | It goes to the memory at the place that is called `Down`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 123      | `mov [Eye_Tilt], eax`             | It copies the number in `eax` into the memory at the place that is called `Eye_Tilt` (4 bytes). The old number there is gone. No flag changes. |
| 124      | `.main_Next:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 125      | `call Next_Picture`               | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 126      | `test eax, eax`                   | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 127      | `jz .main_Close`                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 128      | `movss xmm0, [Step]`              | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 129      | `mulss xmm0, [Turn_Speed]`        | It multiplies `xmm0` by the number in memory at the place that is called `Turn_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 130      | `addss xmm0, [Eye_Angle]`         | It adds the number in memory at the place that is called `Eye_Angle` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 131      | `movss [Eye_Angle], xmm0`         | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 132      | `call Cosine`                     | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 133      | `mulss xmm0, [Away]`              | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 134      | `movss [Eye], xmm0`               | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 135      | `movss xmm0, [Eye_Angle]`         | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 136      | `call Sine`                       | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 137      | `mulss xmm0, [Away]`              | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 138      | `movss [Eye+4], xmm0`             | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 139      | `call Set_View`                   | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 140      | `lea rcx, [House_Corners]`        | It works out the address of `House_Corners` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 141      | `lea rdx, [House_Edges]`          | It works out the address of `House_Edges` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 142      | `mov r8d, 17`                     | It puts the number 17 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 143      | `call Draw_Edges`                 | It calls the function `Draw_Edges`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edges`. When `Draw_Edges` is done, its `ret` comes back to the next line. What `Draw_Edges` does: Draws a body made of edges. |
| 144      | `call Show_Picture`               | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 145      | `jmp .main_Next`                  | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 146      | `.main_Close:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 147      | `call Close_Screen`               | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 148      | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 149      | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 150      | `add rsp, 56`                     | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 151      | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `house` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK076
PS> ..\engine\build.ps1 house
Built: house.exe
PS> gdb -q .\house.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6c484149a in main ()
(gdb) x/i $rip
=> 0x7ff6c484149a <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 76 house
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 451, line 117: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c484149a <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bd35d0     140697839416784        r8  0x10f960           1112416              * rip    0x7ff6c484149e     <main+4>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x109e68           1089128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3bcd33b2e19      4109532605977          cs     0x33               51
  rdx 0x108d10           1084688                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6c484149a` and is now `0x7ff6c484149e`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 451, line 118: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6c484149e <main+4>:    lea    rcx,[rip+0x119b5b]        # 0x7ff6c495b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bd35d0     140697839416784        r8  0x10f960           1112416              * rip    0x7ff6c48414a5     <main+11>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x109e68           1089128                eflags 0x206              [ PF IF ]
* rcx 0x7ff6c495b000     140697836826624        r10 0x3bcd33b2e19      4109532605977          cs     0x33               51
  rdx 0x108d10           1084688                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c495b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6c495b000`. `rip` was `0x7ff6c484149e` and is now `0x7ff6c48414a5`. The instruction is 7 bytes long (`48 8d 0d 5b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 451, line 119: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6c48414a5 <main+11>:    call   0x7ff6c48437e0 <Open_Screen>
(gdb) nexti
[New Thread 15828.0x5f2c]
[New Thread 15828.0x3e1c]
[New Thread 15828.0x1b94]
[New Thread 15828.0x33e8]
[Thread 15828.0x33e8 exited with code 0]
[New Thread 15828.0x57d8]
[New Thread 15828.0xd3c]
[New Thread 15828.0x1348]
[New Thread 15828.0x87c]
[Thread 15828.0x87c exited with code 0]
[Thread 15828.0x57d8 exited with code 1]
[New Thread 15828.0x3c44]
[New Thread 15828.0x6a6c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6c48414aa     <main+16>
  rbx 0x7ff6c4bd3490     140697839416464      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v8_half = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v4_float = {0x330035, 0x70002d, 0x6f0072, 0x65006a}, v2_double = {0x70002d00330035, 0x65006a006f0072}, v16_int8 = {0x35, 0x0, 0x33, 0x0, 0x2d, 0x0, 0x70, 0x0, 0x72, 0x0, 0x6f, 0x0, 0x6a, 0x0, 0x65, 0x0}, v8_int16 = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v4_int32 = {0x330035, 0x70002d, 0x6f0072, 0x65006a}, v2_int64 = {0x70002d00330035, 0x65006a006f0072}, uint128 = 0x65006a006f00720070002d00330035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c4bd35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6c495b000` and is now `0x3c`. `rdx` was `0x108d10` and is now `0x71c18690`. `r8` was `0x10f960` and is now `0xe3830d20`. `r9` was `0x109e68` and is now `0xbeeb8da01859f727`. `r10` was `0x3bcd33b2e19` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6c48414a5` and is now `0x7ff6c48414aa`. The instruction is 5 bytes long (`e8 36 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 451, line 120: `mov eax, [High]`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6c48414aa <main+16>:    mov    eax,DWORD PTR [rip+0x119bf8]        # 0x7ff6c495b0a8 <High>
(gdb) x/4xb 0x7ff6c495b0a8
0x7ff6c495b0a8 <High>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r8  0xe3830d20         3817016608           * rip    0x7ff6c48414b0     <main+22>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c495b0a8
0x7ff6c495b0a8 <High>:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c495b0a8`. That is the place that we call `High`. It copies 4 bytes from the memory at `[High]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0xfb32555e`. That old number is gone now. The memory at `[High]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x42b40000`. `rip` was `0x7ff6c48414aa` and is now `0x7ff6c48414b0`. The instruction is 6 bytes long (`8b 05 f8 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b0a8` (`High`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 5 of 451, line 121: `mov [Eye+8], eax`

*the eye is there*

```text
(gdb) x/i $rip
=> 0x7ff6c48414b0 <main+22>:    mov    DWORD PTR [rip+0x324e3e],eax        # 0x7ff6c4b662f4 <Eye+8>
(gdb) x/4xb 0x7ff6c4b662f4
0x7ff6c4b662f4 <Eye+8>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r8  0xe3830d20         3817016608           * rip    0x7ff6c48414b6     <main+28>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662f4
0x7ff6c4b662f4 <Eye+8>:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662f4`. It copies 4 bytes from `eax` into the memory at `[Eye+8]`. The number is `0x42b40000`. Before, the memory at `[Eye+8]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6c48414b0` and is now `0x7ff6c48414b6`. The instruction is 6 bytes long (`89 05 3e 4e 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c4b662f4` were `00 00 00 00` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 6 of 451, line 122: `mov eax, [Down]`

*load the tilt*

```text
(gdb) x/i $rip
=> 0x7ff6c48414b6 <main+28>:    mov    eax,DWORD PTR [rip+0x119bf0]        # 0x7ff6c495b0ac <Down>
(gdb) x/4xb 0x7ff6c495b0ac
0x7ff6c495b0ac <Down>:    0x00    0x00    0xa0    0xc1
(gdb) stepi
(gdb) info registers
* rax 0xc1a00000         3248488448             r8  0xe3830d20         3817016608           * rip    0x7ff6c48414bc     <main+34>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c495b0ac
0x7ff6c495b0ac <Down>:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c495b0ac`. That is the place that we call `Down`. It copies 4 bytes from the memory at `[Down]` into `eax`. The number is `0xc1a00000`. Before, `eax` held `0x42b40000`. That old number is gone now. The memory at `[Down]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x42b40000` and is now `0xc1a00000`. `rip` was `0x7ff6c48414b6` and is now `0x7ff6c48414bc`. The instruction is 6 bytes long (`8b 05 f0 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b0ac` (`Down`): `00 00 a0 c1`. The lowest byte stands first. Reading does not change them. As a number that is `0xc1a00000`.

#### Step 7 of 451, line 123: `mov [Eye_Tilt], eax`

*the eye looks down*

```text
(gdb) x/i $rip
=> 0x7ff6c48414bc <main+34>:    mov    DWORD PTR [rip+0x324e3a],eax        # 0x7ff6c4b662fc <Eye_Tilt>
(gdb) x/4xb 0x7ff6c4b662fc
0x7ff6c4b662fc <Eye_Tilt>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc1a00000         3248488448             r8  0xe3830d20         3817016608           * rip    0x7ff6c48414c2     <main.main_Next>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662fc
0x7ff6c4b662fc <Eye_Tilt>:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662fc`. It copies 4 bytes from `eax` into the memory at `[Eye_Tilt]`. The number is `0xc1a00000`. Before, the memory at `[Eye_Tilt]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6c48414bc` and is now `0x7ff6c48414c2`. The instruction is 6 bytes long (`89 05 3a 4e 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c4b662fc` were `00 00 00 00` and are now `00 00 a0 c1`. The lowest byte stands first. As a number that is `0xc1a00000`.

#### Step 8 of 451, line 125: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6c48414c2 <main.main_Next>:    call   0x7ff6c4843805 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414c7     <main.main_Next+5>
  rbx 0x7ff6c4bd3490     140697839416464      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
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

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc1a00000` and is now `0x1`. `rcx` was `0x3c` and is now `0x5ffdc0`. `rdx` was `0x71c18690` and is now `0x0`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x10000`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x246`. `rip` was `0x7ff6c48414c2` and is now `0x7ff6c48414c7`. The instruction is 5 bytes long (`e8 3e 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 451, line 126: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6c48414c7 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414c9     <main.main_Next+7>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6c48414c7` and is now `0x7ff6c48414c9`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 451, line 127: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6c48414c9 <main.main_Next+7>:    je     0x7ff6c4841542 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414cb     <main.main_Next+9>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6c48414c9` and is now `0x7ff6c48414cb`. The instruction is 2 bytes long (`74 77`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 451, line 128: `movss xmm0, [Step]`

*load the time of the picture*

```text
(gdb) x/i $rip
=> 0x7ff6c48414cb <main.main_Next+9>:    movss  xmm0,DWORD PTR [rip+0x317b3d]        # 0x7ff6c4b59010 <Step>
(gdb) x/4xb 0x7ff6c4b59010
0x7ff6c4b59010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414d3     <main.main_Next+17>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b59010
0x7ff6c4b59010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b59010`. It copies one float, 4 bytes, from the memory at `[Step]` into `xmm0`. The number is 0.01666667. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c48414cb` and is now `0x7ff6c48414d3`. The instruction is 8 bytes long (`f3 0f 10 05 3d 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c4b59010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 12 of 451, line 129: `mulss xmm0, [Turn_Speed]`

*degrees in this time*

```text
(gdb) x/i $rip
=> 0x7ff6c48414d3 <main.main_Next+17>:    mulss  xmm0,DWORD PTR [rip+0x119bc5]        # 0x7ff6c495b0a0 <Turn_Speed>
(gdb) x/4xb 0x7ff6c495b0a0
0x7ff6c495b0a0 <Turn_Speed>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414db     <main.main_Next+25>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c495b0a0
0x7ff6c495b0a0 <Turn_Speed>:    0x00    0x00    0xf0    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c495b0a0`. That is the place that we call `Turn_Speed`. It calculates with the lowest float of each register: 0.01666667 × 30 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6c48414d3` and is now `0x7ff6c48414db`. The instruction is 8 bytes long (`f3 0f 59 05 c5 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b0a0` (`Turn_Speed`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 13 of 451, line 130: `addss xmm0, [Eye_Angle]`

*add the old angle*

```text
(gdb) x/i $rip
=> 0x7ff6c48414db <main.main_Next+25>:    addss  xmm0,DWORD PTR [rip+0x324e15]        # 0x7ff6c4b662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414e3     <main.main_Next+33>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662f8`. It calculates with the lowest float of each register: 0.5 + 0 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6c48414db` and is now `0x7ff6c48414e3`. The instruction is 8 bytes long (`f3 0f 58 05 15 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c4b662f8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 451, line 131: `movss [Eye_Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6c48414e3 <main.main_Next+33>:    movss  DWORD PTR [rip+0x324e0d],xmm0        # 0x7ff6c4b662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414eb     <main.main_Next+41>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662f8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye_Angle]`. The number is 0.5.
- **Registers:**  `rip` was `0x7ff6c48414e3` and is now `0x7ff6c48414eb`. The instruction is 8 bytes long (`f3 0f 11 05 0d 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c4b662f8` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 15 of 451, line 132: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6c48414eb <main.main_Next+41>:    call   0x7ff6c48416a0 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414f0     <main.main_Next+46>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_double = {0x3f7ffdb9, 0x0}, v16_int8 = {0xb9, 0xfd, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ffdb9, 0x0}, uint128 = 0x3f7ffdb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f23e123, 0x0, 0x0, 0x0}, v2_double = {0x3f23e123, 0x0}, v16_int8 = {0x23, 0xe1, 0x23, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f23e123, 0x0, 0x0, 0x0}, v2_int64 = {0x3f23e123, 0x0}, uint128 = 0x3f23e123}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401c29f8, 0x0, 0x0, 0x0}, v2_double = {0x401c29f8, 0x0}, v16_int8 = {0xf8, 0x29, 0x1c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401c29f8, 0x0, 0x0, 0x0}, v2_int64 = {0x401c29f8, 0x0}, uint128 = 0x401c29f8}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9999653. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff6c48414eb` and is now `0x7ff6c48414f0`. The instruction is 5 bytes long (`e8 b0 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 451, line 133: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x7ff6c48414f0 <main.main_Next+46>:    mulss  xmm0,DWORD PTR [rip+0x119bac]        # 0x7ff6c495b0a4 <Away>
(gdb) x/4xb 0x7ff6c495b0a4
0x7ff6c495b0a4 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c48414f8     <main.main_Next+54>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c495b0a4
0x7ff6c495b0a4 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c495b0a4`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.9999653 × -220 = -219.9924. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6c48414f0` and is now `0x7ff6c48414f8`. The instruction is 8 bytes long (`f3 0f 59 05 ac 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b0a4` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 17 of 451, line 134: `movss [Eye], xmm0`

*X of the eye*

```text
(gdb) x/i $rip
=> 0x7ff6c48414f8 <main.main_Next+54>:    movss  DWORD PTR [rip+0x324dec],xmm0        # 0x7ff6c4b662ec <Eye>
(gdb) x/4xb 0x7ff6c4b662ec
0x7ff6c4b662ec <Eye>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841500     <main.main_Next+62>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662ec
0x7ff6c4b662ec <Eye>:    0x0b    0xfe    0x5b    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is -219.9924.
- **Registers:**  `rip` was `0x7ff6c48414f8` and is now `0x7ff6c4841500`. The instruction is 8 bytes long (`f3 0f 11 05 ec 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c4b662ec` were `00 00 00 00` and are now `0b fe 5b c3`. The lowest byte stands first. As a float that is -219.9924.

#### Step 18 of 451, line 135: `movss xmm0, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6c4841500 <main.main_Next+62>:    movss  xmm0,DWORD PTR [rip+0x324df0]        # 0x7ff6c4b662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841508     <main.main_Next+70>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662f8
0x7ff6c4b662f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm0`. The number is 0.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c4841500` and is now `0x7ff6c4841508`. The instruction is 8 bytes long (`f3 0f 10 05 f0 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c4b662f8`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 19 of 451, line 136: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6c4841508 <main.main_Next+70>:    call   0x7ff6c48416aa <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c484150d     <main.main_Next+75>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_double = {0x3c0ef9be, 0x0}, v16_int8 = {0xbe, 0xf9, 0xe, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_int64 = {0x3c0ef9be, 0x0}, uint128 = 0x3c0ef9be}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_double = {0x3f7fff2b, 0x0}, v16_int8 = {0x2b, 0xff, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7fff2b, 0x0}, uint128 = 0x3f7fff2b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x389fb50f, 0x0, 0x0, 0x0}, v2_double = {0x389fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x38, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x389fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x389fb50f, 0x0}, uint128 = 0x389fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.008726535. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c4841508` and is now `0x7ff6c484150d`. The instruction is 5 bytes long (`e8 9d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 451, line 137: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x7ff6c484150d <main.main_Next+75>:    mulss  xmm0,DWORD PTR [rip+0x119b8f]        # 0x7ff6c495b0a4 <Away>
(gdb) x/4xb 0x7ff6c495b0a4
0x7ff6c495b0a4 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841515     <main.main_Next+83>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c495b0a4
0x7ff6c495b0a4 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c495b0a4`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.008726535 × -220 = -1.919838. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6c484150d` and is now `0x7ff6c4841515`. The instruction is 8 bytes long (`f3 0f 59 05 8f 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b0a4` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 21 of 451, line 138: `movss [Eye+4], xmm0`

*Y of the eye*

```text
(gdb) x/i $rip
=> 0x7ff6c4841515 <main.main_Next+83>:    movss  DWORD PTR [rip+0x324dd3],xmm0        # 0x7ff6c4b662f0 <Eye+4>
(gdb) x/4xb 0x7ff6c4b662f0
0x7ff6c4b662f0 <Eye+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c484151d     <main.main_Next+91>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) x/4xb 0x7ff6c4b662f0
0x7ff6c4b662f0 <Eye+4>:    0x3f    0xbd    0xf5    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c4b662f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is -1.919838.
- **Registers:**  `rip` was `0x7ff6c4841515` and is now `0x7ff6c484151d`. The instruction is 8 bytes long (`f3 0f 11 05 d3 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c4b662f0` were `00 00 00 00` and are now `3f bd f5 bf`. The lowest byte stands first. As a float that is -1.919838.

#### Step 22 of 451, line 139: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6c484151d <main.main_Next+91>:    call   0x7ff6c4844550 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841522     <main.main_Next+96>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_double = {0x3f708fb6, 0x0}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f708fb6, 0x0}, uint128 = 0x3f708fb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_double = {0x3f44e6f4, 0x0}, v16_int8 = {0xf4, 0xe6, 0x44, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f44e6f4, 0x0}, uint128 = 0x3f44e6f4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b439a21, 0x0, 0x0, 0x0}, v2_double = {0x3b439a21, 0x0}, v16_int8 = {0x21, 0x9a, 0x43, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b439a21, 0x0, 0x0, 0x0}, v2_int64 = {0x3b439a21, 0x0}, uint128 = 0x3b439a21}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1bb4, 0x0}, v16_int8 = {0xb4, 0x1b, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1bb4, 0x0}, uint128 = 0x3eaf1bb4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1d43, 0x0}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1d43, 0x0}, uint128 = 0x3eaf1d43}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c484151d` and is now `0x7ff6c4841522`. The instruction is 5 bytes long (`e8 2e 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 451, line 140: `lea rcx, [House_Corners]`

*load the corners*

```text
(gdb) x/i $rip
=> 0x7ff6c4841522 <main.main_Next+96>:    lea    rcx,[rip+0x119add]        # 0x7ff6c495b006 <House_Corners>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841529     <main.main_Next+103>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c495b006` goes into `rcx`. This is the address of `House_Corners`.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x7ff6c495b006`. `rip` was `0x7ff6c4841522` and is now `0x7ff6c4841529`. The instruction is 7 bytes long (`48 8d 0d dd 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 451, line 141: `lea rdx, [House_Edges]`

*load the edges*

```text
(gdb) x/i $rip
=> 0x7ff6c4841529 <main.main_Next+103>:    lea    rdx,[rip+0x119b4e]        # 0x7ff6c495b07e <House_Edges>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c4841530     <main.main_Next+110>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c495b07e` goes into `rdx`. This is the address of `House_Edges`.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff6c495b07e`. `rip` was `0x7ff6c4841529` and is now `0x7ff6c4841530`. The instruction is 7 bytes long (`48 8d 15 4e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 451, line 142: `mov r8d, 17`

*load the number of edges*

```text
(gdb) x/i $rip
=> 0x7ff6c4841530 <main.main_Next+110>:    mov    r8d,0x11
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x11               17                   * rip    0x7ff6c4841536     <main.main_Next+116>
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
0x5ffe80:    0x0000000000000001    0x00007ff6c48410c9
```

- **What:** It puts the number 17 (in hex `0x11`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x11`. `rip` was `0x7ff6c4841530` and is now `0x7ff6c4841536`. The instruction is 6 bytes long (`41 b8 11 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 451, line 143: `call Draw_Edges`

*draw them*

```text
(gdb) x/i $rip
=> 0x7ff6c4841536 <main.main_Next+116>:    call   0x7ff6c4841450 <Draw_Edges.Draw_Edges_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841450     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6c484153b    0x00007ff6c4bd3490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6c4bd3490    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6c484153b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Edges`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6c4841536` and is now `0x7ff6c4841450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `3b 15 84 c4 f6 7f 00 00`. As a number that is `0x7ff6c484153b`.

#### Step 27 of 451, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c4841450 <Draw_Edges.Draw_Edges_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841451     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c4bd3490
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff6c4bd3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6c4841450` and is now `0x7ff6c4841451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `90 34 bd c4 f6 7f 00 00`. As a number that is `0x7ff6c4bd3490`.

#### Step 28 of 451, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c4841451 <Draw_Edges.Draw_Edges_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841453     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff6c4bd3490
0x5ffe48:    0x00007ff6c484153b    0x00007ff6c4bd3490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6c4841451` and is now `0x7ff6c4841453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 29 of 451, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c4841453 <Draw_Edges.Draw_Edges_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841455     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
0x5ffe50:    0x00007ff6c4bd3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number 1084688 (in hex `0x108d10`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff6c4841453` and is now `0x7ff6c4841455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `10 8d 10 00 00 00 00 00`. As a number that is 1084688 (in hex `0x108d10`).

#### Step 30 of 451, line 84: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c4841455 <Draw_Edges.Draw_Edges_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841459     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c4bd3490     140697839416464        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff6c4841455` and is now `0x7ff6c4841459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 451, line 85: `mov rbx, rcx`

*keep the corners*

```text
(gdb) x/i $rip
=> 0x7ff6c4841459 <Draw_Edges.Draw_Edges_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c484145c     <Draw_Edges.Draw_Ed…
* rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6c495b006`. Before, `rbx` held `0x7ff6c4bd3490`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6c4bd3490` and is now `0x7ff6c495b006`. `rip` was `0x7ff6c4841459` and is now `0x7ff6c484145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 451, line 86: `mov r12, rdx`

*keep the edges*

```text
(gdb) x/i $rip
=> 0x7ff6c484145c <Draw_Edges.Draw_Edges_Push_Registers+12>:    mov    r12,rdx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c484145f     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x108d10           1084688                es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It copies 8 bytes from `rdx` into `r12`. The number is `0x7ff6c495b07e`. Before, `r12` held `1`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff6c495b07e`. `rip` was `0x7ff6c484145c` and is now `0x7ff6c484145f`. The instruction is 3 bytes long (`49 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 451, line 87: `mov r13d, r8d`

*keep their number*

```text
(gdb) x/i $rip
=> 0x7ff6c484145f <Draw_Edges.Draw_Edges_Push_Registers+15>:    mov    r13d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                   * r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It copies 4 bytes from `r8d` into `r13d`. The number is 17 (in hex `0x11`). Before, `r13d` held `0x108d10`. That old number is gone now. `r8d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x108d10` and is now `0x11`. `rip` was `0x7ff6c484145f` and is now `0x7ff6c4841462`. The instruction is 3 bytes long (`45 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 451, line 89: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff6c495b07e
0x7ff6c495b07e <House_Edges>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b07e
0x7ff6c495b07e <House_Edges>:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b07e`. That is the address: `0x7ff6c495b07e`. That is the place that we call `House_Edges`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff6c4841462` and is now `0x7ff6c4841467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b07e` (`House_Edges`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 35 of 451, line 90: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c484146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff6c4841467` and is now `0x7ff6c484146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 451, line 91: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c484146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff6c495b07f
0x7ff6c495b07f <House_Edges+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630      * r10 0x1                1                      cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b07f
0x7ff6c495b07f <House_Edges+1>:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b07e`. It calculates `r12+0x1` and gets `0x7ff6c495b07f`. That is the place that we call `House_Edges+1`. It takes the small number `1` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff6c484146a` and is now `0x7ff6c4841470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b07f` (`House_Edges+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 37 of 451, line 92: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630      * r10 0xc                12                     cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `r10d`.
- **Registers:**  `r10` was `0x1` and is now `0xc`. `rip` was `0x7ff6c4841470` and is now `0x7ff6c4841474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 451, line 93: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c4841478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0xc                12                     cs     0x33               51
  rdx 0x7ff6c495b07e     140697836826750        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `rax` holds `0`. The result `0x7ff6c495b006` goes into `rcx`. This is the address of `House_Corners`.
- **Registers:**  `rip` was `0x7ff6c4841474` and is now `0x7ff6c4841478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 451, line 94: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x11               17                   * rip    0x7ff6c484147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0xc                12                     cs     0x33               51
* rdx 0x7ff6c495b012     140697836826642        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `r10` holds 12 (in hex `0xc`). The result `0x7ff6c495b012` goes into `rdx`. This is the address of `House_Corners+12`.
- **Registers:**  `rdx` was `0x7ff6c495b07e` and is now `0x7ff6c495b012`. `rip` was `0x7ff6c4841478` and is now `0x7ff6c484147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 451, line 95: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6c484147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xff88ff39         4287168313           * rip    0x7ff6c4841482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b006     140697836826630        r10 0xc                12                     cs     0x33               51
  rdx 0x7ff6c495b012     140697836826642        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held 17 (in hex `0x11`). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x11` and is now `0xff88ff39`. `rip` was `0x7ff6c484147c` and is now `0x7ff6c4841482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 451, line 96: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff6c48446ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6c4bcb048     140697839382600      * r8  0x955d990          156621200            * rip    0x7ff6c4841487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630      * r9  0x955d990          156621200            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x960efd0          157347792              cs     0x33               51
* rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b07e     140697836826750        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43720000, 0x0, 0x0, 0x0}, v2_double = {0x43720000, 0x0}, v16_int8 = {0x0, 0x0, 0x72, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4372, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43720000, 0x0, 0x0, 0x0}, v2_int64 = {0x43720000, 0x0}, uint128 = 0x43720000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_double = {0x3fc5a931, 0x0}, v16_int8 = {0x31, 0xa9, 0xc5, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xa931, 0x3fc5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc5a931, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc5a931, 0x0}, uint128 = 0x3fc5a931}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439ccc47, 0x0, 0x0, 0x0}, v2_double = {0x439ccc47, 0x0}, v16_int8 = {0x47, 0xcc, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcc47, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439ccc47, 0x0, 0x0, 0x0}, v2_int64 = {0x439ccc47, 0x0}, uint128 = 0x439ccc47}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21d718e, 0x0, 0x0, 0x0}, v2_double = {0xc21d718e, 0x0}, v16_int8 = {0x8e, 0x71, 0x1d, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x718e, 0xc21d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21d718e, 0x0, 0x0, 0x0}, v2_int64 = {0xc21d718e, 0x0}, uint128 = 0xc21d718e}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff6c4bcb048`. `rcx` was `0x7ff6c495b006` and is now `0xff`. `rdx` was `0x7ff6c495b012` and is now `0x7ff6c4bcb048`. `r8` was `0xff88ff39` and is now `0x955d990`. `r9` was `0x10000` and is now `0x955d990`. `r10` was `0xc` and is now `0x960efd0`. `rip` was `0x7ff6c4841482` and is now `0x7ff6c4841487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 451, line 97: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x212              [ AF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x11               17                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r12` held `0x7ff6c495b07e`. The processor calculates 0x7ff6c495b07e + 2 = 0x7ff6c495b080 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff6c495b07e` and is now `0x7ff6c495b080`. `rip` was `0x7ff6c4841487` and is now `0x7ff6c484148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 451, line 98: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c484148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                   * r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r13d` held 17 (in hex `0x11`). `dec` subtracts 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `r13` was `0x11` and is now `0x10`. `rip` was `0x7ff6c484148b` and is now `0x7ff6c484148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 451, line 99: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c484148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c4841462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c484148e` and is now `0x7ff6c4841462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 451, line 89: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff6c495b080
0x7ff6c495b080 <House_Edges+2>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x955d990          156621200            * rip    0x7ff6c4841467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b080
0x7ff6c495b080 <House_Edges+2>:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b080`. That is the address: `0x7ff6c495b080`. That is the place that we call `House_Edges+2`. It takes the small number `1` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x7ff6c4bcb048` and is now `0x1`. `rip` was `0x7ff6c4841462` and is now `0x7ff6c4841467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b080` (`House_Edges+2`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 46 of 451, line 90: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0x955d990          156621200            * rip    0x7ff6c484146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rip` was `0x7ff6c4841467` and is now `0x7ff6c484146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 451, line 91: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c484146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff6c495b081
0x7ff6c495b081 <House_Edges+3>:    0x02
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x955d990          156621200            * rip    0x7ff6c4841470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x2                2                      cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b081
0x7ff6c495b081 <House_Edges+3>:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b080`. It calculates `r12+0x1` and gets `0x7ff6c495b081`. That is the place that we call `House_Edges+3`. It takes the small number `2` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r10` was `0x960efd0` and is now `0x2`. `rip` was `0x7ff6c484146a` and is now `0x7ff6c4841470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b081` (`House_Edges+3`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 451, line 92: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x955d990          156621200            * rip    0x7ff6c4841474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x18               24                     cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `r10d`.
- **Registers:**  `r10` was `0x2` and is now `0x18`. `rip` was `0x7ff6c4841470` and is now `0x7ff6c4841474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 451, line 93: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x955d990          156621200            * rip    0x7ff6c4841478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
* rcx 0x7ff6c495b012     140697836826642        r10 0x18               24                     cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `rax` holds 12 (in hex `0xc`). The result `0x7ff6c495b012` goes into `rcx`. This is the address of `House_Corners+12`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff6c495b012`. `rip` was `0x7ff6c4841474` and is now `0x7ff6c4841478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 451, line 94: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x955d990          156621200            * rip    0x7ff6c484147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b012     140697836826642        r10 0x18               24                     cs     0x33               51
* rdx 0x7ff6c495b01e     140697836826654        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `r10` holds 24 (in hex `0x18`). The result `0x7ff6c495b01e` goes into `rdx`. This is the address of `House_Corners+24`.
- **Registers:**  `rdx` was `0x7ff6c4bcb048` and is now `0x7ff6c495b01e`. `rip` was `0x7ff6c4841478` and is now `0x7ff6c484147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 451, line 95: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6c484147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0xc                12                   * r8  0xff88ff39         4287168313           * rip    0x7ff6c4841482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b012     140697836826642        r10 0x18               24                     cs     0x33               51
  rdx 0x7ff6c495b01e     140697836826654        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x955d990`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x955d990` and is now `0xff88ff39`. `rip` was `0x7ff6c484147c` and is now `0x7ff6c4841482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 451, line 96: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff6c48446ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6c4bcb048     140697839382600      * r8  0x955d990          156621200            * rip    0x7ff6c4841487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x960efd0          157347792              cs     0x33               51
* rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b080     140697836826752        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43710000, 0x0, 0x0, 0x0}, v2_double = {0x43710000, 0x0}, v16_int8 = {0x0, 0x0, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43710000, 0x0, 0x0, 0x0}, v2_int64 = {0x43710000, 0x0}, uint128 = 0x43710000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_double = {0x3f87fe7a, 0x0}, v16_int8 = {0x7a, 0xfe, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfe7a, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f87fe7a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f87fe7a, 0x0}, uint128 = 0x3f87fe7a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_double = {0x4371d1b2, 0x0}, v16_int8 = {0xb2, 0xd1, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd1b2, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4371d1b2, 0x0, 0x0, 0x0}, v2_int64 = {0x4371d1b2, 0x0}, uint128 = 0x4371d1b2}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_double = {0xc21c3fee, 0x0}, v16_int8 = {0xee, 0x3f, 0x1c, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x3fee, 0xc21c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc21c3fee, 0x0, 0x0, 0x0}, v2_int64 = {0xc21c3fee, 0x0}, uint128 = 0xc21c3fee}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x7ff6c4bcb048`. `rcx` was `0x7ff6c495b012` and is now `0xff`. `rdx` was `0x7ff6c495b01e` and is now `0x7ff6c4bcb048`. `r8` was `0xff88ff39` and is now `0x955d990`. `r10` was `0x18` and is now `0x960efd0`. `rip` was `0x7ff6c4841482` and is now `0x7ff6c4841487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 451, line 97: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0x10               16                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r12` held `0x7ff6c495b080`. The processor calculates 0x7ff6c495b080 + 2 = 0x7ff6c495b082 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff6c495b080` and is now `0x7ff6c495b082`. `rip` was `0x7ff6c4841487` and is now `0x7ff6c484148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 451, line 98: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c484148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x216              [ PF AF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                   * r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r13d` held 16 (in hex `0x10`). `dec` subtracts 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `r13` was `0x10` and is now `0xf`. `rip` was `0x7ff6c484148b` and is now `0x7ff6c484148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 451, line 99: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c484148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c4841462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x216              [ PF AF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c484148e` and is now `0x7ff6c4841462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 451, line 89: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff6c495b082
0x7ff6c495b082 <House_Edges+4>:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x955d990          156621200            * rip    0x7ff6c4841467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x216              [ PF AF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b082
0x7ff6c495b082 <House_Edges+4>:    0x02
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b082`. That is the address: `0x7ff6c495b082`. That is the place that we call `House_Edges+4`. It takes the small number `2` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rax` was `0x7ff6c4bcb048` and is now `0x2`. `rip` was `0x7ff6c4841462` and is now `0x7ff6c4841467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b082` (`House_Edges+4`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 451, line 90: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r8  0x955d990          156621200            * rip    0x7ff6c484146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 2 × 12 = 24. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rip` was `0x7ff6c4841467` and is now `0x7ff6c484146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 451, line 91: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c484146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff6c495b083
0x7ff6c495b083 <House_Edges+5>:    0x03
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x955d990          156621200            * rip    0x7ff6c4841470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x3                3                      cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b083
0x7ff6c495b083 <House_Edges+5>:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b082`. It calculates `r12+0x1` and gets `0x7ff6c495b083`. That is the place that we call `House_Edges+5`. It takes the small number `3` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r10` was `0x960efd0` and is now `0x3`. `rip` was `0x7ff6c484146a` and is now `0x7ff6c4841470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b083` (`House_Edges+5`): `03`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 451, line 92: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x955d990          156621200            * rip    0x7ff6c4841474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0xff               255                  * r10 0x24               36                     cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It multiplies with a sign: 3 × 12 = 36. The result goes into `r10d`.
- **Registers:**  `r10` was `0x3` and is now `0x24`. `rip` was `0x7ff6c4841470` and is now `0x7ff6c4841474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 451, line 93: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x955d990          156621200            * rip    0x7ff6c4841478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
* rcx 0x7ff6c495b01e     140697836826654        r10 0x24               36                     cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `rax` holds 24 (in hex `0x18`). The result `0x7ff6c495b01e` goes into `rcx`. This is the address of `House_Corners+24`.
- **Registers:**  `rcx` was `0xff` and is now `0x7ff6c495b01e`. `rip` was `0x7ff6c4841474` and is now `0x7ff6c4841478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 451, line 94: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x955d990          156621200            * rip    0x7ff6c484147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b01e     140697836826654        r10 0x24               36                     cs     0x33               51
* rdx 0x7ff6c495b02a     140697836826666        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff6c495b006` and `r10` holds 36 (in hex `0x24`). The result `0x7ff6c495b02a` goes into `rdx`. This is the address of `House_Corners+36`.
- **Registers:**  `rdx` was `0x7ff6c4bcb048` and is now `0x7ff6c495b02a`. `rip` was `0x7ff6c4841478` and is now `0x7ff6c484147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 451, line 95: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6c484147c <Draw_Edges.Draw_Edges_Next+26>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0xff88ff39         4287168313           * rip    0x7ff6c4841482     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x206              [ PF IF ]
  rcx 0x7ff6c495b01e     140697836826654        r10 0x24               36                     cs     0x33               51
  rdx 0x7ff6c495b02a     140697836826666        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x955d990`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x955d990` and is now `0xff88ff39`. `rip` was `0x7ff6c484147c` and is now `0x7ff6c4841482`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 451, line 96: `call Draw_Edge`

*draw the edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841482 <Draw_Edges.Draw_Edges_Next+32>:    call   0x7ff6c48446ff <Draw_Edge>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6c4bcb048     140697839382600      * r8  0x955d990          156621200            * rip    0x7ff6c4841487     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x960efd0          157347792              cs     0x33               51
* rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b082     140697836826754        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x439c8000, 0x0, 0x0, 0x0}, v2_double = {0x439c8000, 0x0}, v16_int8 = {0x0, 0x80, 0x9c, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x439c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x439c8000, 0x0, 0x0, 0x0}, v2_int64 = {0x439c8000, 0x0}, uint128 = 0x439c8000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_double = {0x3f879ff3, 0x0}, v16_int8 = {0xf3, 0x9f, 0x87, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x9ff3, 0x3f87, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f879ff3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f879ff3, 0x0}, uint128 = 0x3f879ff3}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437163ab, 0x0, 0x0, 0x0}, v2_double = {0x437163ab, 0x0}, v16_int8 = {0xab, 0x63, 0x71, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x63ab, 0x4371, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437163ab, 0x0, 0x0, 0x0}, v2_int64 = {0x437163ab, 0x0}, uint128 = 0x437163ab}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc29286ca, 0x0, 0x0, 0x0}, v2_double = {0xc29286ca, 0x0}, v16_int8 = {0xca, 0x86, 0x92, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x86ca, 0xc292, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc29286ca, 0x0, 0x0, 0x0}, v2_int64 = {0xc29286ca, 0x0}, uint128 = 0xc29286ca}
```

- **What:** It calls a function that we did not write: `Draw_Edge`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6c4bcb048`. `rcx` was `0x7ff6c495b01e` and is now `0xff`. `rdx` was `0x7ff6c495b02a` and is now `0x7ff6c4bcb048`. `r8` was `0xff88ff39` and is now `0x955d990`. `r10` was `0x24` and is now `0x960efd0`. `rip` was `0x7ff6c4841482` and is now `0x7ff6c4841487`. The instruction is 5 bytes long (`e8 78 32 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 451, line 97: `add r12, 2`

*go to the next edge*

```text
(gdb) x/i $rip
=> 0x7ff6c4841487 <Draw_Edges.Draw_Edges_Next+37>:    add    r12,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148b     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x206              [ PF IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff6c495b084     140697836826756        ds     0x2b               43
  rdi 0x2e               46                     r13 0xf                15                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r12` held `0x7ff6c495b082`. The processor calculates 0x7ff6c495b082 + 2 = 0x7ff6c495b084 and puts the result into `r12`.
- **Registers:**  `r12` was `0x7ff6c495b082` and is now `0x7ff6c495b084`. `rip` was `0x7ff6c4841487` and is now `0x7ff6c484148b`. The instruction is 4 bytes long (`49 83 c4 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 451, line 98: `dec r13d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x7ff6c484148b <Draw_Edges.Draw_Edges_Next+41>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c484148e     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200            * eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b084     140697836826756        ds     0x2b               43
  rdi 0x2e               46                   * r13 0xe                14                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** `r13d` held 15 (in hex `0xf`). `dec` subtracts 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `r13` was `0xf` and is now `0xe`. `rip` was `0x7ff6c484148b` and is now `0x7ff6c484148e`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 451, line 99: `jnz .Draw_Edges_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c484148e <Draw_Edges.Draw_Edges_Next+44>:    jne    0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c4bcb048     140697839382600        r8  0x955d990          156621200            * rip    0x7ff6c4841462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b084     140697836826756        ds     0x2b               43
  rdi 0x2e               46                     r13 0xe                14                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Edges_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c484148e` and is now `0x7ff6c4841462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 451, line 89: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff6c4841462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff6c495b084
0x7ff6c495b084 <House_Edges+6>:    0x03
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x955d990          156621200            * rip    0x7ff6c4841467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff6c495b006     140697836826630        r9  0x955d990          156621200              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960efd0          157347792              cs     0x33               51
  rdx 0x7ff6c4bcb048     140697839382600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6c495b084     140697836826756        ds     0x2b               43
  rdi 0x2e               46                     r13 0xe                14                     es     0x2b               43
  rbp 0x7ff6c4bd3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x1088a0           1083552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000000002e    0x00007ff6c48445ad
0x5ffe20:    0x0000000000004100    0x00007ff6c4bd3490
0x5ffe30:    0x0000000000108d10    0x0000000000000001
0x5ffe40:    0x00007ff6c4bd3490    0x00007ff6c484153b
(gdb) x/1xb 0x7ff6c495b084
0x7ff6c495b084 <House_Edges+6>:    0x03
```

- **What:** First the processor works out the address. `r12` holds `0x7ff6c495b084`. That is the address: `0x7ff6c495b084`. That is the place that we call `House_Edges+6`. It takes the small number `3` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `rax` was `0x7ff6c4bcb048` and is now `0x3`. `rip` was `0x7ff6c4841462` and is now `0x7ff6c4841467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c495b084` (`House_Edges+6`): `03`. The lowest byte stands first. Reading does not change them.

**This page shows the steps 40 to 150 of the 341 steps of `cube`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

**This page shows the steps 1 to 67 of the 451 steps of `house`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

---

## More Programs

The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) shows the steps of the other programs of this chapter, too: `broken` (351), `fixed` (341), `floor` (760), `fly` (972).

[Back to Week 76](WEEK076.md)
