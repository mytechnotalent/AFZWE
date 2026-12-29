# Week 64a: Every Line and Every Step in GDB

This is the second notebook of [Week 64](WEEK064.md), *Threads: Locks, Deadlocks and Loading While the Game Goes On*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 63a](../WEEK063/WEEK063a.md) has stopped. There you also find the source code of `door`, and the way into `gdb`.

#### Step 8 of 101, line 113: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a9 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632      * r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314ac     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x6bd108           7065864                eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff73b131470`. Before, `r8` held `0x6bb000`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x6bb000` and is now `0x7ff73b131470`. `rip` was `0x7ff73b1314a9` and is now `0x7ff73b1314ac`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 101, line 114: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ac <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314af     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328      * r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `0`. Before, `r9` held `0x6bd108`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x6bd108` and is now `0x0`. `rip` was `0x7ff73b1314ac` and is now `0x7ff73b1314af`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 101, line 115: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff73b1314af <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314b1     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 991106160 (in hex `0x3b131470`).
- **Registers:**  `rcx` was `0x7ff73b131470` and is now `0x0`. `rip` was `0x7ff73b1314af` and is now `0x7ff73b1314b1`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 101, line 116: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314b1 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314b3     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff73b1314b1` and is now `0x7ff73b1314b3`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 101, line 117: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff73b1314b3 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0xc0    0x98    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314bc     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000005ffe90
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ffd15fe98c0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff73b1314b3` and is now `0x7ff73b1314bc`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe30` were `c0 98 fe 15 fd 7f 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 13 of 101, line 118: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314bc <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x90    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b137170     140699824779632        r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314c5     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xd4d0be2fca7f     233993009089151        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff73b1314bc` and is now `0x7ff73b1314c5`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe38` were `90 fe 5f 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 14 of 101, line 119: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff73b1314c5 <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff73b132958 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xb0               176                  * r8  0x5ff6a8           6289064              * rip    0x7ff73b1314ca     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xbd9fa8392e2b0000 -4782919315703005184 * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b131507
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 176 (in hex `0xb0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73b137170` and is now `0xb0`. `rcx` was `0x0` and is now `0xbd9fa8392e2b0000`. `r8` was `0x7ff73b131470` and is now `0x5ff6a8`. `r10` was `0xd4d0be2fca7f` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff73b1314c5` and is now `0x7ff73b1314ca`. The instruction is 5 bytes long (`e8 8e 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 101, line 121: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ca <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314ce     <Start_Thread.Start…
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b131507    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff73b1314ca` and is now `0x7ff73b1314ce`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 101, line 122: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ce <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b131507     <main+24>
  rbx 0x7ff73b137040     140699824779328        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131507`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff73b1314ce` and is now `0x7ff73b131507`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `07 15 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 101, line 162: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff73b131507 <main+24>:    mov    rbx,rax
(gdb) stepi
[New Thread 26372.0x65ac]
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b13150a     <main+27>
* rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 176 (in hex `0xb0`). Before, `rbx` held `0x7ff73b137040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff73b137040` and is now `0xb0`. `rip` was `0x7ff73b131507` and is now `0x7ff73b13150a`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 101, line 163: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff73b13150a <main+27>:    lea    rcx,[rip+0xffffffffffffff5f]        # 0x7ff73b131470 <Work.Work_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b131511     <main+34>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73b131470` goes into `rcx`.
- **Registers:**  `rcx` was `0xbd9fa8392e2b0000` and is now `0x7ff73b131470`. `rip` was `0x7ff73b13150a` and is now `0x7ff73b131511`. The instruction is 7 bytes long (`48 8d 0d 5f ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 101, line 164: `mov edx, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff73b131511 <main+34>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b131516     <main+39>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff73b131511` and is now `0x7ff73b131516`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 101, line 165: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x7ff73b131516 <main+39>:    call   0x7ff73b1314a5 <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314a5     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b13151b    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b13151b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff73b131516` and is now `0x7ff73b1314a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `1b 15 13 3b f7 7f 00 00`. As a number that is `0x7ff73b13151b`.

#### Step 21 of 101, line 112: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a5 <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314a9     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff73b1314a5` and is now `0x7ff73b1314a9`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 101, line 113: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a9 <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                  * r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314ac     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff73b131470`. Before, `r8` held `0x5ff6a8`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x5ff6a8` and is now `0x7ff73b131470`. `rip` was `0x7ff73b1314a9` and is now `0x7ff73b1314ac`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 101, line 114: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ac <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314af     <Start_Thread.Start…
  rbx 0xb0               176                  * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff73b131470     140699824755824        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `1`. Before, `r9` held `0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x0` and is now `0x1`. `rip` was `0x7ff73b1314ac` and is now `0x7ff73b1314af`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 101, line 115: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff73b1314af <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314b1     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 991106160 (in hex `0x3b131470`).
- **Registers:**  `rcx` was `0x7ff73b131470` and is now `0x0`. `rip` was `0x7ff73b1314af` and is now `0x7ff73b1314b1`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 101, line 116: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314b1 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314b3     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `1`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff73b1314b1` and is now `0x7ff73b1314b3`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 101, line 117: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff73b1314b3 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314bc     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff73b1314b3` and is now `0x7ff73b1314bc`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe30`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 27 of 101, line 118: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314bc <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb0               176                    r8  0x7ff73b131470     140699824755824      * rip    0x7ff73b1314c5     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff73b1314bc` and is now `0x7ff73b1314c5`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe38`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 101, line 119: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff73b1314c5 <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff73b132958 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xbc               188                  * r8  0x5ff6a8           6289064              * rip    0x7ff73b1314ca     <Start_Thread.Start…
  rbx 0xb0               176                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff73b137048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002d    0x00007ff73b13151b
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 188 (in hex `0xbc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb0` and is now `0xbc`. `rcx` was `0x0` and is now `0xbd9fa8392e2b0000`. `r8` was `0x7ff73b131470` and is now `0x5ff6a8`. `r9` was `0x1` and is now `0x0`. `rip` was `0x7ff73b1314c5` and is now `0x7ff73b1314ca`. The instruction is 5 bytes long (`e8 8e 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 101, line 121: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ca <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
[New Thread 26372.0x4c10]
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314ce     <Start_Thread.Start…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b13151b    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff73b1314ca` and is now `0x7ff73b1314ce`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 101, line 122: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ce <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b13151b     <main+44>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b13151b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff73b1314ce` and is now `0x7ff73b13151b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `1b 15 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 101, line 166: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff73b13151b <main+44>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b13151e     <main+47>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xbd9fa8392e2b0000 -4782919315703005184   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0xac    0x41    0x0f    0x00    0x94    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 188 (in hex `0xbc`). Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0xbc`. `rip` was `0x7ff73b13151b` and is now `0x7ff73b13151e`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 101, line 167: `mov rcx, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x7ff73b13151e <main+47>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b131521     <main+50>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0xa4    0x41    0x0f    0x00    0x9c    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0xbd9fa8392e2b0000`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xbd9fa8392e2b0000` and is now `0xb0`. `rip` was `0x7ff73b13151e` and is now `0x7ff73b131521`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 101, line 168: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff73b131521 <main+50>:    call   0x7ff73b1314cf <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314cf     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b131526    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0xc6    0x40    0x0f    0x00    0x7a    0x01    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131526`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff73b131521` and is now `0x7ff73b1314cf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `26 15 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131526`.

#### Step 34 of 101, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314cf <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314d0     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x9b    0x3d    0x0f    0x00    0xa5    0x04    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 176 (in hex `0xb0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff73b1314cf` and is now `0x7ff73b1314d0`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 00 00 00 00 00 00 00`. As a number that is 176 (in hex `0xb0`).

#### Step 35 of 101, line 135: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d0 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314d4     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0xdb    0x3c    0x0f    0x00    0x65    0x05    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff73b1314d0` and is now `0x7ff73b1314d4`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 101, line 136: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d4 <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314d7     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x54    0x3c    0x0f    0x00    0xec    0x05    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 176 (in hex `0xb0`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff73b1314d4` and is now `0x7ff73b1314d7`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 101, line 137: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d7 <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff73b1314dc     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x54    0x3c    0x0f    0x00    0xec    0x05    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff73b1314d7` and is now `0x7ff73b1314dc`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 101, line 138: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff73b1314dc <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff73b132900 <WaitForSingleObject>
(gdb) nexti
[Thread 26372.0x4c10 exited with code 0]
[Thread 26372.0x65ac exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff73b1314e1     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xbc` and is now `0x0`. `rcx` was `0xb0` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ff6a8` and is now `0x5ffd78`. `rip` was `0x7ff73b1314dc` and is now `0x7ff73b1314e1`. The instruction is 5 bytes long (`e8 1f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 101, line 139: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e1 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff73b1314e4     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb0               176                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 176 (in hex `0xb0`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb0`. `rip` was `0x7ff73b1314e1` and is now `0x7ff73b1314e4`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 101, line 140: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e4 <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff73b132960 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff73b1314e9     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb0` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff73b1314e4` and is now `0x7ff73b1314e9`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 101, line 142: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e9 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314ed     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff73b131526
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff73b1314e9` and is now `0x7ff73b1314ed`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 101, line 143: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ed <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314ee     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b131526    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 176 (in hex `0xb0`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff73b1314ed` and is now `0x7ff73b1314ee`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b0 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 101, line 144: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ee <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b131526     <main+55>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131526`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff73b1314ee` and is now `0x7ff73b131526`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `26 15 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 101, line 169: `mov rcx, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x7ff73b131526 <main+55>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b131529     <main+58>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is 188 (in hex `0xbc`). Before, `rcx` held `0x7ffd189765d4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0xbc`. `rip` was `0x7ff73b131526` and is now `0x7ff73b131529`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 101, line 170: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff73b131529 <main+58>:    call   0x7ff73b1314cf <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314cf     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b13152e    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b13152e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff73b131529` and is now `0x7ff73b1314cf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `2e 15 13 3b f7 7f 00 00`. As a number that is `0x7ff73b13152e`.

#### Step 46 of 101, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314cf <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314d0     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 176 (in hex `0xb0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff73b1314cf` and is now `0x7ff73b1314d0`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 00 00 00 00 00 00 00`. As a number that is 176 (in hex `0xb0`).

#### Step 47 of 101, line 135: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d0 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314d4     <Wait_For.Wait_For_…
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff73b1314d0` and is now `0x7ff73b1314d4`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 101, line 136: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d4 <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314d7     <Wait_For.Wait_For_…
* rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 188 (in hex `0xbc`). Before, `rbx` held 176 (in hex `0xb0`). That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0xb0` and is now `0xbc`. `rip` was `0x7ff73b1314d4` and is now `0x7ff73b1314d7`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 101, line 137: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff73b1314d7 <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314dc     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b0    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b0
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff73b1314d7` and is now `0x7ff73b1314dc`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 101, line 138: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff73b1314dc <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff73b132900 <WaitForSingleObject>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff73b1314e1     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0xbc` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ffde8` and is now `0x5ffd78`. `rip` was `0x7ff73b1314dc` and is now `0x7ff73b1314e1`. The instruction is 5 bytes long (`e8 1f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 101, line 139: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e1 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff73b1314e4     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 188 (in hex `0xbc`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xbc`. `rip` was `0x7ff73b1314e1` and is now `0x7ff73b1314e4`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 101, line 140: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e4 <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff73b132960 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff73b1314e9     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xbc` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff73b1314e4` and is now `0x7ff73b1314e9`. The instruction is 5 bytes long (`e8 77 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 101, line 142: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314e9 <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314ed     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b0    0x00007ff73b13152e
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff73b1314e9` and is now `0x7ff73b1314ed`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 101, line 143: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ed <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b1314ee     <Wait_For.Wait_For_…
* rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff73b13152e    0x00007ff73b137040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 176 (in hex `0xb0`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0xbc` and is now `0xb0`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff73b1314ed` and is now `0x7ff73b1314ee`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b0 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 101, line 144: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b1314ee <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b13152e     <main+63>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b13152e`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff73b1314ee` and is now `0x7ff73b13152e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `2e 15 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 101, line 171: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73b13152e <main+63>:    lea    rcx,[rip+0x1ad7]        # 0x7ff73b13300c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b131535     <main+70>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff73b13300c     140699824762892        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73b13300c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0x7ff73b13300c`. `rip` was `0x7ff73b13152e` and is now `0x7ff73b131535`. The instruction is 7 bytes long (`48 8d 0d d7 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 101, line 172: `mov edx, [Coins]`

*load the left bag*

```text
(gdb) x/i $rip
=> 0x7ff73b131535 <main+70>:    mov    edx,DWORD PTR [rip+0x1ac5]        # 0x7ff73b133000 <__data_start__>
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff73b13153b     <main+76>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff73b13300c     140699824762892        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133000`. That is the place that we call `Coins`. It copies 4 bytes from the memory at `[Coins]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Coins]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff73b131535` and is now `0x7ff73b13153b`. The instruction is 6 bytes long (`8b 15 c5 1a 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73b133000` (`Coins`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 58 of 101, line 173: `mov r8d, [Coins+4]`

*load the right bag*

```text
(gdb) x/i $rip
=> 0x7ff73b13153b <main+76>:    mov    r8d,DWORD PTR [rip+0x1ac2]        # 0x7ff73b133004 <__data_start__+4>
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x40    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0xf4240            1000000              * rip    0x7ff73b131542     <main+83>
  rbx 0xb0               176                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff73b13300c     140699824762892        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x40    0x42    0x0f    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133004`. That is the place that we call `Coins+4`. It copies 4 bytes from the memory at `[Coins+4]` into `r8d`. The number is 1000000 (in hex `0xf4240`). Before, `r8d` held `0x5ffde8`. That old number is gone now. The memory at `[Coins+4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0xf4240`. `rip` was `0x7ff73b13153b` and is now `0x7ff73b131542`. The instruction is 7 bytes long (`44 8b 05 c2 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73b133004` (`Coins+4`): `40 42 0f 00`. The lowest byte stands first. Reading does not change them. As a number that is 1000000 (in hex `0xf4240`).

#### Step 59 of 101, line 174: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff73b131542 <main+83>:    call   0x7ff73b1326a0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b131547     <main.main_Pop_Regi…
  rbx 0xb0               176                  * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa69           6290025                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000000
0x5ffe60:    0x00000000000f4240    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x16`. `rcx` was `0x7ff73b13300c` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0xf4240` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa69`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff73b131542` and is now `0x7ff73b131547`. The instruction is 5 bytes long (`e8 59 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 101, line 176: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff73b131547 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b131549     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73b137040    0x0000000000000000
0x5ffe60:    0x00000000000f4240    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x7ff73b131547` and is now `0x7ff73b131549`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 101, line 177: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b131549 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b13154d     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73b137040
0x5ffe88:    0x00007ff73b1310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73b131560    0x00000000005ffedc
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff73b131549` and is now `0x7ff73b13154d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 101, line 178: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b13154d <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b13154f     <main.main_Pop_Regi…
  rbx 0xb0               176                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73b137040    0x00007ff73b1310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73b131560
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xbc` and is now `0x1`. `rip` was `0x7ff73b13154d` and is now `0x7ff73b13154f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 101, line 179: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b13154f <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b131550     <main.main_Pop_Regi…
* rbx 0x7ff73b137040     140699824779328        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73b1310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73b131560    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff73b137040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xb0` and is now `0x7ff73b137040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff73b13154f` and is now `0x7ff73b131550`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 101, line 180: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff73b131550 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73b1310c9     <__tmainCRTStartup+…
  rbx 0x7ff73b137040     140699824779328        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa69           6290025                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6bbf20           7061280                es     0x2b               43
  rbp 0x7ff73b137048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6bbeb0           7061168                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73b131560
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b1310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff73b131550` and is now `0x7ff73b1310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```powershell
(gdb) run
(gdb) tbreak *main-127
(gdb) continue
```

#### Step 65 of 101, line 84: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b131470 <Work.Work_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b131470     140699824755824        r8  0x0                0                    * rip    0x7ff73b131474     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 12910424 (in hex `0xc4ff58`). The processor calculates 12910424 − 40 = 12910384 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0xc4ff58` and is now `0xc4ff30`. `rip` was `0x7ff73b131470` and is now `0x7ff73b131474`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 66 of 101, line 86: `call Enter_Door`

*wait until nobody is inside*

```text
(gdb) x/i $rip
=> 0x7ff73b131474 <Work.Work_Next>:    call   0x7ff73b131450 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73b131470     140699824755824        r8  0x0                0                    * rip    0x7ff73b131450     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131479`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Enter_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff28`. `rip` was `0x7ff73b131474` and is now `0x7ff73b131450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0xc4ff28`, holds `79 14 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131479`.

#### Step 67 of 101, line 52: `mov eax, 1`

*1 means closed*

```text
(gdb) x/i $rip
=> 0x7ff73b131450 <Enter_Door.Enter_Door_Try>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x0                0                    * rip    0x7ff73b131455     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x3b131470`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff73b131470` and is now `0x1`. `rip` was `0x7ff73b131450` and is now `0x7ff73b131455`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 101, line 53: `xchg eax, [Door]`

*close it, and see how it was*

```text
(gdb) x/i $rip
=> 0x7ff73b131455 <Enter_Door.Enter_Door_Try+5>:    xchg   DWORD PTR [rip+0x1bad],eax        # 0x7ff73b133008 <Door>
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13145b     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133008`. That is the place that we call `Door`. It swaps two numbers. The memory at `[rip+0x1bad]` held `0` and `eax` held `1`. Now it is the other way around, and no other thread can come in between.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff73b131455` and is now `0x7ff73b13145b`. The instruction is 6 bytes long (`87 05 ad 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133008` (`Door`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 69 of 101, line 54: `cmp eax, 0`

*was it open?*

```text
(gdb) x/i $rip
=> 0x7ff73b13145b <Enter_Door.Enter_Door_Try+11>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13145e     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73b13145b` and is now `0x7ff73b13145e`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 101, line 55: `je .Enter_Door_Done`

*yes, we are inside*

```text
(gdb) x/i $rip
=> 0x7ff73b13145e <Enter_Door.Enter_Door_Try+14>:    je     0x7ff73b131464 <Enter_Door.Enter_Door_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131464     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Enter_Door_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff73b13145e` and is now `0x7ff73b131464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 101, line 59: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b131464 <Enter_Door.Enter_Door_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131479     <Work.Work_Next+5>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131479`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc4ff28` and is now `0xc4ff30`. `rip` was `0x7ff73b131464` and is now `0x7ff73b131479`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc4ff28`. There stood `79 14 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 101, line 87: `mov r10d, [Coins]`

*load the left bag*

```text
(gdb) x/i $rip
=> 0x7ff73b131479 <Work.Work_Next+5>:    mov    r10d,DWORD PTR [rip+0x1b80]        # 0x7ff73b133000 <__data_start__>
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131480     <Work.Work_Next+12>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133000`. That is the place that we call `Coins`. It copies 4 bytes from the memory at `[Coins]` into `r10d`. The number is 1000000 (in hex `0xf4240`). Before, `r10d` held `0`. That old number is gone now. The memory at `[Coins]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0xf4240`. `rip` was `0x7ff73b131479` and is now `0x7ff73b131480`. The instruction is 7 bytes long (`44 8b 15 80 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73b133000` (`Coins`): `40 42 0f 00`. The lowest byte stands first. Reading does not change them. As a number that is 1000000 (in hex `0xf4240`).

#### Step 73 of 101, line 88: `cmp r10d, 0`

*is it empty?*

```text
(gdb) x/i $rip
=> 0x7ff73b131480 <Work.Work_Next+12>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131484     <Work.Work_Next+16>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds 1000000 (in hex `0xf4240`), with the number `0`. Secretly it subtracts: 1000000 − 0 = 1000000. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73b131480` and is now `0x7ff73b131484`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 101, line 89: `je .Work_Empty`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff73b131484 <Work.Work_Next+16>:    je     0x7ff73b131499 <Work.Work_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131486     <Work.Work_Next+18>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff73b131484` and is now `0x7ff73b131486`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 101, line 90: `dec dword [Coins]`

*take one coin*

```text
(gdb) x/i $rip
=> 0x7ff73b131486 <Work.Work_Next+18>:    dec    DWORD PTR [rip+0x1b74]        # 0x7ff73b133000 <__data_start__>
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x40    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13148c     <Work.Work_Next+24>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x216              [ PF AF IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x00    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133000`. That is the place that we call `Coins`. The memory at `[Coins]` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `rip` was `0x7ff73b131486` and is now `0x7ff73b13148c`. The instruction is 6 bytes long (`ff 0d 74 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133000` (`Coins`) were `40 42 0f 00` and are now `3f 42 0f 00`. The lowest byte stands first. As a number that is 999999 (in hex `0xf423f`).

#### Step 76 of 101, line 91: `inc dword [Coins+4]`

*put it into the right bag*

```text
(gdb) x/i $rip
=> 0x7ff73b13148c <Work.Work_Next+24>:    inc    DWORD PTR [rip+0x1b72]        # 0x7ff73b133004 <__data_start__+4>
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131492     <Work.Work_Next+30>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133004`. That is the place that we call `Coins+4`. The memory at `[Coins+4]` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rip` was `0x7ff73b13148c` and is now `0x7ff73b131492`. The instruction is 6 bytes long (`ff 05 72 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133004` (`Coins+4`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 77 of 101, line 92: `call Leave_Door`

*let the others in*

```text
(gdb) x/i $rip
=> 0x7ff73b131492 <Work.Work_Next+30>:    call   0x7ff73b131465 <Leave_Door.Leave_Door_Open>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131465     <Leave_Door.Leave_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131497    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131497`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Leave_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff28`. `rip` was `0x7ff73b131492` and is now `0x7ff73b131465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0xc4ff28`, holds `97 14 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131497`.

#### Step 78 of 101, line 71: `mov dword [Door], 0`

*0 means open*

```text
(gdb) x/i $rip
=> 0x7ff73b131465 <Leave_Door.Leave_Door_Open>:    mov    DWORD PTR [rip+0x1b99],0x0        # 0x7ff73b133008 <Door>
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13146f     <Leave_Door.Leave_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131497    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133008`. That is the place that we call `Door`. It puts the number `0` into the memory at `[Door]`. That fills 4 bytes. Before, the memory at `[Door]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff73b131465` and is now `0x7ff73b13146f`. The instruction is 10 bytes long (`c7 05 99 1b 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133008` (`Door`) were `01 00 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 79 of 101, line 72: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b13146f <Leave_Door.Leave_Door_Open+10>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131497     <Work.Work_Next+35>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131497`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc4ff28` and is now `0xc4ff30`. `rip` was `0x7ff73b13146f` and is now `0x7ff73b131497`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc4ff28`. There stood `97 14 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 101, line 93: `jmp .Work_Next`

*next coin*

```text
(gdb) x/i $rip
=> 0x7ff73b131497 <Work.Work_Next+35>:    jmp    0x7ff73b131474 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131474     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Work_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff73b131497` and is now `0x7ff73b131474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 101, line 86: `call Enter_Door`

*wait until nobody is inside*

```text
(gdb) x/i $rip
=> 0x7ff73b131474 <Work.Work_Next>:    call   0x7ff73b131450 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131450     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131479`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Enter_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff28`. `rip` was `0x7ff73b131474` and is now `0x7ff73b131450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0xc4ff28`, holds `79 14 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131479`.

#### Step 82 of 101, line 52: `mov eax, 1`

*1 means closed*

```text
(gdb) x/i $rip
=> 0x7ff73b131450 <Enter_Door.Enter_Door_Try>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x0                0                    * rip    0x7ff73b131455     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff73b131450` and is now `0x7ff73b131455`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 101, line 53: `xchg eax, [Door]`

*close it, and see how it was*

```text
(gdb) x/i $rip
=> 0x7ff73b131455 <Enter_Door.Enter_Door_Try+5>:    xchg   DWORD PTR [rip+0x1bad],eax        # 0x7ff73b133008 <Door>
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13145b     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133008`. That is the place that we call `Door`. It swaps two numbers. The memory at `[rip+0x1bad]` held `0` and `eax` held `1`. Now it is the other way around, and no other thread can come in between.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff73b131455` and is now `0x7ff73b13145b`. The instruction is 6 bytes long (`87 05 ad 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133008` (`Door`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 84 of 101, line 54: `cmp eax, 0`

*was it open?*

```text
(gdb) x/i $rip
=> 0x7ff73b13145b <Enter_Door.Enter_Door_Try+11>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13145e     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73b13145b` and is now `0x7ff73b13145e`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 101, line 55: `je .Enter_Door_Done`

*yes, we are inside*

```text
(gdb) x/i $rip
=> 0x7ff73b13145e <Enter_Door.Enter_Door_Try+14>:    je     0x7ff73b131464 <Enter_Door.Enter_Door_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131464     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Enter_Door_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff73b13145e` and is now `0x7ff73b131464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 101, line 59: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b131464 <Enter_Door.Enter_Door_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131479     <Work.Work_Next+5>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131479`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc4ff28` and is now `0xc4ff30`. `rip` was `0x7ff73b131464` and is now `0x7ff73b131479`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc4ff28`. There stood `79 14 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 87 of 101, line 87: `mov r10d, [Coins]`

*load the left bag*

```text
(gdb) x/i $rip
=> 0x7ff73b131479 <Work.Work_Next+5>:    mov    r10d,DWORD PTR [rip+0x1b80]        # 0x7ff73b133000 <__data_start__>
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131480     <Work.Work_Next+12>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133000`. That is the place that we call `Coins`. It copies 4 bytes from the memory at `[Coins]` into `r10d`. The number is 999999 (in hex `0xf423f`). Before, `r10d` held `0xf4240`. That old number is gone now. The memory at `[Coins]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0xf4240` and is now `0xf423f`. `rip` was `0x7ff73b131479` and is now `0x7ff73b131480`. The instruction is 7 bytes long (`44 8b 15 80 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73b133000` (`Coins`): `3f 42 0f 00`. The lowest byte stands first. Reading does not change them. As a number that is 999999 (in hex `0xf423f`).

#### Step 88 of 101, line 88: `cmp r10d, 0`

*is it empty?*

```text
(gdb) x/i $rip
=> 0x7ff73b131480 <Work.Work_Next+12>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131484     <Work.Work_Next+16>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds 999999 (in hex `0xf423f`), with the number `0`. Secretly it subtracts: 999999 − 0 = 999999. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73b131480` and is now `0x7ff73b131484`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 101, line 89: `je .Work_Empty`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff73b131484 <Work.Work_Next+16>:    je     0x7ff73b131499 <Work.Work_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131486     <Work.Work_Next+18>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff73b131484` and is now `0x7ff73b131486`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 101, line 90: `dec dword [Coins]`

*take one coin*

```text
(gdb) x/i $rip
=> 0x7ff73b131486 <Work.Work_Next+18>:    dec    DWORD PTR [rip+0x1b74]        # 0x7ff73b133000 <__data_start__>
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3f    0x42    0x0f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13148c     <Work.Work_Next+24>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3e    0x42    0x0f    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3e    0x42    0x0f    0x00    0x01    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133000`. That is the place that we call `Coins`. The memory at `[Coins]` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `rip` was `0x7ff73b131486` and is now `0x7ff73b13148c`. The instruction is 6 bytes long (`ff 0d 74 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133000` (`Coins`) were `3f 42 0f 00` and are now `3e 42 0f 00`. The lowest byte stands first. As a number that is 999998 (in hex `0xf423e`).

#### Step 91 of 101, line 91: `inc dword [Coins+4]`

*put it into the right bag*

```text
(gdb) x/i $rip
=> 0x7ff73b13148c <Work.Work_Next+24>:    inc    DWORD PTR [rip+0x1b72]        # 0x7ff73b133004 <__data_start__+4>
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131492     <Work.Work_Next+30>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73b133004
0x7ff73b133004 <__data_start__+4>:    0x02    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3e    0x42    0x0f    0x00    0x02    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133004`. That is the place that we call `Coins+4`. The memory at `[Coins+4]` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rip` was `0x7ff73b13148c` and is now `0x7ff73b131492`. The instruction is 6 bytes long (`ff 05 72 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133004` (`Coins+4`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 92 of 101, line 92: `call Leave_Door`

*let the others in*

```text
(gdb) x/i $rip
=> 0x7ff73b131492 <Work.Work_Next+30>:    call   0x7ff73b131465 <Leave_Door.Leave_Door_Open>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131465     <Leave_Door.Leave_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131497    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3e    0x42    0x0f    0x00    0x02    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b131497`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Leave_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff28`. `rip` was `0x7ff73b131492` and is now `0x7ff73b131465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0xc4ff28`, holds `97 14 13 3b f7 7f 00 00`. As a number that is `0x7ff73b131497`.

#### Step 93 of 101, line 71: `mov dword [Door], 0`

*0 means open*

```text
(gdb) x/i $rip
=> 0x7ff73b131465 <Leave_Door.Leave_Door_Open>:    mov    DWORD PTR [rip+0x1b99],0x0        # 0x7ff73b133008 <Door>
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b13146f     <Leave_Door.Leave_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131497    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/4xb 0x7ff73b133008
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x3e    0x42    0x0f    0x00    0x02    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73b133008`. That is the place that we call `Door`. It puts the number `0` into the memory at `[Door]`. That fills 4 bytes. Before, the memory at `[Door]` held `1`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff73b131465` and is now `0x7ff73b13146f`. The instruction is 10 bytes long (`c7 05 99 1b 00 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73b133008` (`Door`) were `01 00 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 94 of 101, line 72: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b13146f <Leave_Door.Leave_Door_Open+10>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131497     <Work.Work_Next+35>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x8b    0x41    0x0f    0x00    0xb5    0x00    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73b131497`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc4ff28` and is now `0xc4ff30`. `rip` was `0x7ff73b13146f` and is now `0x7ff73b131497`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc4ff28`. There stood `97 14 13 3b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 95 of 101, line 93: `jmp .Work_Next`

*next coin*

```text
(gdb) x/i $rip
=> 0x7ff73b131497 <Work.Work_Next+35>:    jmp    0x7ff73b131474 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131474     <Work.Work_Next>
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x28    0x41    0x0f    0x00    0x18    0x01    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Work_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff73b131497` and is now `0x7ff73b131474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-143
(gdb) continue
```

#### Step 96 of 101, line 56: `pause`

*give the other one some time*

```text
(gdb) x/i $rip
=> 0x7ff73b131460 <Enter_Door.Enter_Door_Try+16>:    pause
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff73b131462     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x9c    0x3e    0x0f    0x00    0xa4    0x03    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It waits a tiny moment. A thread that waits for another one uses it to be polite to the processor.
- **Registers:**  `rip` was `0x7ff73b131460` and is now `0x7ff73b131462`. The instruction is 2 bytes long (`f3 90`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 101, line 57: `jmp .Enter_Door_Try`

*try again*

```text
(gdb) x/i $rip
=> 0x7ff73b131462 <Enter_Door.Enter_Door_Try+18>:    jmp    0x7ff73b131450 <Enter_Door.Enter_Door_Try>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff73b131450     <Enter_Door.Enter_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xf423f            999999                 cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b131479    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x9c    0x3e    0x0f    0x00    0xa4    0x03    0x00    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Enter_Door_Try`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff73b131462` and is now `0x7ff73b131450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-86
(gdb) continue
```

#### Step 98 of 101, line 95: `call Leave_Door`

*let the others in*

```text
(gdb) x/i $rip
=> 0x7ff73b131499 <Work.Work_Empty>:    call   0x7ff73b131465 <Leave_Door.Leave_Door_Open>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b131465     <Leave_Door.Leave_D…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff28           0xc4ff28               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff28:    0x00007ff73b13149e    0x0000000000000000
0xc4ff38:    0x0000000000000000    0x0000000000000000
0xc4ff48:    0x0000000000000000    0x0000000000000000
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x01    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff73b13149e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Leave_Door`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff28`. `rip` was `0x7ff73b131499` and is now `0x7ff73b131465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0xc4ff28`, holds `9e 14 13 3b f7 7f 00 00`. As a number that is `0x7ff73b13149e`.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-81
(gdb) continue
```

#### Step 99 of 101, line 96: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff73b13149e <Work.Work_Empty+5>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b1314a0     <Work.Work_Pop_Regi…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xc4ff30           0xc4ff30               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff30:    0x0000000000000000    0x0000000000000000
0xc4ff40:    0x0000000000000000    0x0000000000000000
0xc4ff50:    0x0000000000000000    0x00007ffd17d5dda7
0xc4ff60:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff73b13149e` and is now `0x7ff73b1314a0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 101, line 98: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a0 <Work.Work_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff73b1314a4     <Work.Work_Pop_Regi…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824      * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff58           0xc4ff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff58:    0x00007ffd17d5dda7    0x0000000000000000
0xc4ff68:    0x0000000000000000    0x0000000000000000
0xc4ff78:    0x0000000000000000    0x0000000000000000
0xc4ff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 12910384 (in hex `0xc4ff30`). The processor calculates 12910384 + 40 = 12910424 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0xc4ff30` and is now `0xc4ff58`. `rip` was `0x7ff73b1314a0` and is now `0x7ff73b1314a4`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 101 of 101, line 99: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff73b1314a4 <Work.Work_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ffd17d5dda7     <KERNEL32!BaseThrea…
  rbx 0x0                0                      r9  0x7ff73b131470     140699824755824        eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff73b131470     140699824755824        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
* rsp 0xc4ff60           0xc4ff60               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xc4ff60:    0x0000000000000000    0x0000000000000000
0xc4ff70:    0x0000000000000000    0x0000000000000000
0xc4ff80:    0x0000000000000000    0x00007ffd188d9c6c
0xc4ff90:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff73b133000
0x7ff73b133000 <__data_start__>:    0x00    0x00    0x00    0x00    0x40    0x42    0x0f    0x00
0x7ff73b133008 <Door>:    0x00    0x00    0x00    0x00    0x6c    0x65    0x66    0x74
0x7ff73b133010 <Text+4>:    0x20    0x25    0x64    0x2c    0x20    0x72    0x69    0x67
0x7ff73b133018 <Text+12>:    0x68    0x74    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffd17d5dda7`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0xc4ff58` and is now `0xc4ff60`. `rip` was `0x7ff73b1314a4` and is now `0x7ffd17d5dda7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0xc4ff58`. There stood `a7 dd d5 17 fd 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `halves.asm`: the source code

```nasm
;
; FILE: halves.asm
;
; DESCRIPTION:
; Two threads share the work.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

HALF                          equ 1000000                       ; numbers for each thread
FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Sums:
  dq        0, 0                                                ; one sum for each thread
Text:
  db        "sum %lld", 10, 0                                   ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds one half of the numbers.
;
; @details Half 0 begins at 0, half 1 begins in the middle.
;
; @param   rcx  number of the half
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r11d, ecx                                           ; keep the number of the half
  imul      r10d, ecx, HALF                                     ; here begins this half
  mov       r9d, HALF                                           ; so many numbers
  xor       eax, eax                                            ; nothing is added yet
.Work_Next:
  add       rax, r10                                            ; add one number
  inc       r10d                                                ; go to the next one
  dec       r9d                                                 ; one number less
  jnz       .Work_Next                                          ; repeat for all
  lea       r10, [Sums]                                         ; load address of the sums
  mov       [r10+r11*8], rax                                    ; store our own sum
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rcx  address of the function
; @param   rdx  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, places 5 and 6, 8 more
  mov       r8, rcx                                             ; place 3: the function
  mov       r9, rdx                                             ; place 4: the number for it
  xor       ecx, ecx                                            ; place 1: nothing special
  xor       edx, edx                                            ; place 2: normal size of the stack
  mov       qword [rsp+32], 0                                   ; place 5: start at once
  mov       qword [rsp+40], 0                                   ; place 6: no second name
  call      CreateThread                                        ; ask Windows
.Start_Thread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rcx  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       edx, FOREVER                                        ; wait as long as necessary
  call      WaitForSingleObject                                 ; wait
  mov       rcx, rbx                                            ; load the name
  call      CloseHandle                                         ; nobody needs it any more
.Wait_For_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Adds the numbers from 0 to 1999999 in two halves.
;
; @details Each thread has a sum of its own, so nobody has to wait.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, [Sums]                                         ; load the first sum
  add       rdx, [Sums+8]                                       ; add the second one
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern CloseHandle`            | `CloseHandle` is not in this file. The linker finds it in a library. |
| 15       | `extern CreateThread`           | `CreateThread` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern WaitForSingleObject`    | `WaitForSingleObject` is not in this file. The linker finds it in a library. |
| 19       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `HALF equ 1000000`              | It gives a number a name: `HALF` means `1000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `FOREVER equ -1`                | It gives a number a name: `FOREVER` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Sums:`                         | A name for the memory that follows. In the code, `Sums` is the address of its first byte, and `[Sums]` is what lies there. |
| 30       | `dq 0, 0`                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 31       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "sum %lld", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `Work:`                         | The function `Work` begins here. What it does: Adds one half of the numbers. |
| 49       | `.Work_Start:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Start`. |
| 50       | `mov r11d, ecx`                 | It copies the number in `ecx` into `r11d`. `ecx` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 51       | `imul r10d, ecx, HALF`          | It multiplies the number in `ecx` by the number `HALF` (that is 1000000) and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 52       | `mov r9d, HALF`                 | It puts the number `HALF` (that is 1000000) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 53       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 54       | `.Work_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Work_Next`. |
| 55       | `add rax, r10`                  | It adds the number in `r10` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 56       | `inc r10d`                      | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 57       | `dec r9d`                       | It subtracts 1 from `r9d` (4 bytes). Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `jnz .Work_Next`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Work_Next`. If no, it simply goes on with the next line. |
| 59       | `lea r10, [Sums]`               | It works out the address of `Sums` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `mov [r10+r11*8], rax`          | It copies the number in `rax` into the memory at the address in `r10` plus `r11` times 8 (8 bytes). The old number there is gone. No flag changes. |
| 61       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 62       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `Start_Thread:`                 | The function `Start_Thread` begins here. What it does: Starts a function as a thread of its own. |
| 74       | `.Start_Thread_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Push_Registers`. |
| 75       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `mov r8, rcx`                   | It copies the number in `rcx` into `r8`. `rcx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 77       | `mov r9, rdx`                   | It copies the number in `rdx` into `r9`. `rdx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 78       | `xor ecx, ecx`                  | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 79       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 80       | `mov qword [rsp+32], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 81       | `mov qword [rsp+40], 0`         | It copies the number 0 into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 82       | `call CreateThread`             | It calls the function `CreateThread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CreateThread`. When `CreateThread` is done, its `ret` comes back to the next line. What `CreateThread` does: starts a thread. |
| 83       | `.Start_Thread_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Thread_Pop_Registers`. |
| 84       | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 85       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 95       | `Wait_For:`                     | The function `Wait_For` begins here. What it does: Waits until a thread is at its end. |
| 96       | `.Wait_For_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Push_Registers`. |
| 97       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 98       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 99       | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 100      | `mov edx, FOREVER`              | It puts the number `FOREVER` (that is -1) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 101      | `call WaitForSingleObject`      | It calls the function `WaitForSingleObject`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WaitForSingleObject`. When `WaitForSingleObject` is done, its `ret` comes back to the next line. What `WaitForSingleObject` does: waits for a thread. |
| 102      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 103      | `call CloseHandle`              | It calls the function `CloseHandle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseHandle`. When `CloseHandle` is done, its `ret` comes back to the next line. What `CloseHandle` does: closes a file. |
| 104      | `.Wait_For_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Wait_For_Pop_Registers`. |
| 105      | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 106      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 117      | `main:`                         | The function `main` begins here. What it does: Adds the numbers from 0 to 1999999 in two halves. |
| 118      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 119      | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 120      | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 121      | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 122      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 123      | `mov edx, 0`                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 124      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 125      | `mov rbx, rax`                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 126      | `lea rcx, [Work]`               | It works out the address of `Work` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 127      | `mov edx, 1`                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 128      | `call Start_Thread`             | It calls the function `Start_Thread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Thread`. When `Start_Thread` is done, its `ret` comes back to the next line. What `Start_Thread` does: Starts a function as a thread of its own. |
| 129      | `mov r12, rax`                  | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 130      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 131      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 132      | `mov rcx, r12`                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 133      | `call Wait_For`                 | It calls the function `Wait_For`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Wait_For`. When `Wait_For` is done, its `ret` comes back to the next line. What `Wait_For` does: Waits until a thread is at its end. |
| 134      | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 135      | `mov rdx, [Sums]`               | It goes to the memory at the place that is called `Sums`, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 136      | `add rdx, [Sums+8]`             | It adds the number in memory at the address of `Sums` plus 8 to `rdx` (8 bytes). The sum stays in `rdx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 137      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 138      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 139      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 140      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 141      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 142      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 143      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `halves` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK064
PS> nasm -f win64 halves.asm
PS> gcc halves.obj -o halves.exe
PS> gdb -q .\halves.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff787d114c5 in main ()
(gdb) x/i $rip
=> 0x7ff787d114c5 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 64 halves
```

> **This program has more than one thread.** While you do one step, the other thread works, too, and the system decides who comes first. So your steps can come in another order than ours, and a loop that waits can turn more often or less often. That is not a mistake. It is exactly what this lesson is about. Go by the line that `x/i $rip` shows, and find its words in the steps of the book.

#### Step 1 of 80, line 119: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114c5 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d114c6     <main+1>
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x6e8810           7243792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d11530
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff787d17040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff787d114c5` and is now `0x7ff787d114c6`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 d1 87 f7 7f 00 00`. As a number that is `0x7ff787d17040`.

#### Step 2 of 80, line 120: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114c6 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d114c8     <main+3>
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x6e8810           7243792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
0x5ffe88:    0x00007ff787d110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d11530    0x00000000005ffedc
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff787d114c6` and is now `0x7ff787d114c8`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 80, line 121: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114c8 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d114cc     <main+7>
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x6e8810           7243792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff787d114c8` and is now `0x7ff787d114cc`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 80, line 122: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff787d114cc <main+7>:    lea    rcx,[rip+0xffffffffffffff7d]        # 0x7ff787d11450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d114d3     <main+14>
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
* rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x6e8810           7243792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff787d11450` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff787d11450`. `rip` was `0x7ff787d114cc` and is now `0x7ff787d114d3`. The instruction is 7 bytes long (`48 8d 0d 7d ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 80, line 123: `mov edx, 0`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff787d114d3 <main+14>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d114d8     <main+19>
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x6e8810`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6e8810` and is now `0x0`. `rip` was `0x7ff787d114d3` and is now `0x7ff787d114d8`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 80, line 124: `call Start_Thread`

*start the first one*

```text
(gdb) x/i $rip
=> 0x7ff787d114d8 <main+19>:    call   0x7ff787d1147b <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d1147b     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x206              [ PF IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114dd    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d114dd`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d114d8` and is now `0x7ff787d1147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `dd 14 d1 87 f7 7f 00 00`. As a number that is `0x7ff787d114dd`.

#### Step 7 of 80, line 75: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff787d1147b <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x6ebea0           7257760              * rip    0x7ff787d1147f     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328              * eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff787d1147b` and is now `0x7ff787d1147f`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 80, line 76: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff787d1147f <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888      * r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11482     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x6ed078           7262328                eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff787d11450`. Before, `r8` held `0x6ebea0`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x6ebea0` and is now `0x7ff787d11450`. `rip` was `0x7ff787d1147f` and is now `0x7ff787d11482`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 80, line 77: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff787d11482 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11485     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584      * r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `0`. Before, `r9` held `0x6ed078`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x6ed078` and is now `0x0`. `rip` was `0x7ff787d11482` and is now `0x7ff787d11485`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 80, line 78: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff787d11485 <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11487     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0x87d11450`.
- **Registers:**  `rcx` was `0x7ff787d11450` and is now `0x0`. `rip` was `0x7ff787d11485` and is now `0x7ff787d11487`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 80, line 79: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d11487 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11489     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff787d11487` and is now `0x7ff787d11489`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 80, line 80: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff787d11489 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0xc0    0x98    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11492     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000005ffe90
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ffd15fe98c0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff787d11489` and is now `0x7ff787d11492`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe30` were `c0 98 fe 15 fd 7f 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 13 of 80, line 81: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff787d11492 <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x90    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d17170     140701112299888        r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d1149b     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x667e601807b2     112692964100018        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff787d11492` and is now `0x7ff787d1149b`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe38` were `90 fe 5f 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 14 of 80, line 82: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff787d1149b <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff787d12938 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xb8               184                  * r8  0x5ff6a8           6289064              * rip    0x7ff787d114a0     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x9d1c0cd1e4340000 -7125806414790656000 * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114dd
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 184 (in hex `0xb8`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff787d17170` and is now `0xb8`. `rcx` was `0x0` and is now `0x9d1c0cd1e4340000`. `r8` was `0x7ff787d11450` and is now `0x5ff6a8`. `r10` was `0x667e601807b2` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff787d1149b` and is now `0x7ff787d114a0`. The instruction is 5 bytes long (`e8 98 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 80, line 84: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a0 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
[New Thread 8772.0x7e8]
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114a4     <Start_Thread.Start…
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114dd    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff787d114a0` and is now `0x7ff787d114a4`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 80, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d114a4 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114dd     <main+24>
  rbx 0x7ff787d17040     140701112299584        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d114dd`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d114a4` and is now `0x7ff787d114dd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `dd 14 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 80, line 125: `mov rbx, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff787d114dd <main+24>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114e0     <main+27>
* rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 184 (in hex `0xb8`). Before, `rbx` held `0x7ff787d17040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff787d17040` and is now `0xb8`. `rip` was `0x7ff787d114dd` and is now `0x7ff787d114e0`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 80, line 126: `lea rcx, [Work]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff787d114e0 <main+27>:    lea    rcx,[rip+0xffffffffffffff69]        # 0x7ff787d11450 <Work.Work_Start>
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114e7     <main+34>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff787d11450` goes into `rcx`.
- **Registers:**  `rcx` was `0x9d1c0cd1e4340000` and is now `0x7ff787d11450`. `rip` was `0x7ff787d114e0` and is now `0x7ff787d114e7`. The instruction is 7 bytes long (`48 8d 0d 69 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 80, line 127: `mov edx, 1`

*load the number for it*

```text
(gdb) x/i $rip
=> 0x7ff787d114e7 <main+34>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114ec     <main+39>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
* rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff787d114e7` and is now `0x7ff787d114ec`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 80, line 128: `call Start_Thread`

*start the second one*

```text
(gdb) x/i $rip
=> 0x7ff787d114ec <main+39>:    call   0x7ff787d1147b <Start_Thread.Start_Thread_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d1147b     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114f1    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d114f1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Start_Thread`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d114ec` and is now `0x7ff787d1147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `f1 14 d1 87 f7 7f 00 00`. As a number that is `0x7ff787d114f1`.

#### Step 21 of 80, line 75: `sub rsp, 56`

*32 bytes, places 5 and 6, 8 more*

```text
(gdb) x/i $rip
=> 0x7ff787d1147b <Start_Thread.Start_Thread_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x5ff6a8           6289064              * rip    0x7ff787d1147f     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 56 = 6290960 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe10`. `rip` was `0x7ff787d1147b` and is now `0x7ff787d1147f`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 80, line 76: `mov r8, rcx`

*place 3: the function*

```text
(gdb) x/i $rip
=> 0x7ff787d1147f <Start_Thread.Start_Thread_Push_Registers+4>:    mov    r8,rcx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                  * r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11482     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `r8`. The number is `0x7ff787d11450`. Before, `r8` held `0x5ff6a8`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x5ff6a8` and is now `0x7ff787d11450`. `rip` was `0x7ff787d1147f` and is now `0x7ff787d11482`. The instruction is 3 bytes long (`49 89 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 80, line 77: `mov r9, rdx`

*place 4: the number for it*

```text
(gdb) x/i $rip
=> 0x7ff787d11482 <Start_Thread.Start_Thread_Push_Registers+7>:    mov    r9,rdx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11485     <Start_Thread.Start…
  rbx 0xb8               184                  * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff787d11450     140701112276048        r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdx` into `r9`. The number is `1`. Before, `r9` held `0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x0` and is now `0x1`. `rip` was `0x7ff787d11482` and is now `0x7ff787d11485`. The instruction is 3 bytes long (`49 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 80, line 78: `xor ecx, ecx`

*place 1: nothing special*

```text
(gdb) x/i $rip
=> 0x7ff787d11485 <Start_Thread.Start_Thread_Push_Registers+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11487     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x1                1                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0x87d11450`.
- **Registers:**  `rcx` was `0x7ff787d11450` and is now `0x0`. `rip` was `0x7ff787d11485` and is now `0x7ff787d11487`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 80, line 79: `xor edx, edx`

*place 2: normal size of the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d11487 <Start_Thread.Start_Thread_Push_Registers+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11489     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `1`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff787d11487` and is now `0x7ff787d11489`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 80, line 80: `mov qword [rsp+32], 0`

*place 5: start at once*

```text
(gdb) x/i $rip
=> 0x7ff787d11489 <Start_Thread.Start_Thread_Push_Registers+14>:    mov    QWORD PTR [rsp+0x20],0x0
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d11492     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/8xb 0x5ffe30
0x5ffe30:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x20` and gets `0x5ffe30`. It puts the number `0` into the memory at `[rsp+32]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff787d11489` and is now `0x7ff787d11492`. The instruction is 9 bytes long (`48 c7 44 24 20 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe30`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 27 of 80, line 81: `mov qword [rsp+40], 0`

*place 6: no second name*

```text
(gdb) x/i $rip
=> 0x7ff787d11492 <Start_Thread.Start_Thread_Push_Registers+23>:    mov    QWORD PTR [rsp+0x28],0x0
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb8               184                    r8  0x7ff787d11450     140701112276048      * rip    0x7ff787d1149b     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/8xb 0x5ffe38
0x5ffe38:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290960 (in hex `0x5ffe10`). It calculates `rsp+0x28` and gets `0x5ffe38`. It puts the number `0` into the memory at `[rsp+40]`. That fills 8 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff787d11492` and is now `0x7ff787d1149b`. The instruction is 9 bytes long (`48 c7 44 24 28 00 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe38`: `00 00 00 00 00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 80, line 82: `call CreateThread`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff787d1149b <Start_Thread.Start_Thread_Push_Registers+32>:    call   0x7ff787d12938 <CreateThread>
(gdb) nexti
(gdb) info registers
* rax 0xbc               188                  * r8  0x5ff6a8           6289064              * rip    0x7ff787d114a0     <Start_Thread.Start…
  rbx 0xb8               184                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d17048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x000000000000002f    0x00007ff787d114f1
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CreateThread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 188 (in hex `0xbc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb8` and is now `0xbc`. `rcx` was `0x0` and is now `0x9d1c0cd1e4340000`. `r8` was `0x7ff787d11450` and is now `0x5ff6a8`. `r9` was `0x1` and is now `0x0`. `rip` was `0x7ff787d1149b` and is now `0x7ff787d114a0`. The instruction is 5 bytes long (`e8 98 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 80, line 84: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a0 <Start_Thread.Start_Thread_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114a4     <Start_Thread.Start…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114f1    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290960 (in hex `0x5ffe10`). The processor calculates 6290960 + 56 = 6291016 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe48`. `rip` was `0x7ff787d114a0` and is now `0x7ff787d114a4`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 80, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d114a4 <Start_Thread.Start_Thread_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114f1     <main+44>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d114f1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d114a4` and is now `0x7ff787d114f1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `f1 14 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 80, line 129: `mov r12, rax`

*keep its name*

```text
(gdb) x/i $rip
=> 0x7ff787d114f1 <main+44>:    mov    r12,rax
(gdb) stepi
[New Thread 8772.0xe8c]
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114f4     <main+47>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x9d1c0cd1e4340000 -7125806414790656000   r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 188 (in hex `0xbc`). Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0xbc`. `rip` was `0x7ff787d114f1` and is now `0x7ff787d114f4`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 80, line 130: `mov rcx, rbx`

*load the first name*

```text
(gdb) x/i $rip
=> 0x7ff787d114f4 <main+47>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114f7     <main+50>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 184 (in hex `0xb8`). Before, `rcx` held `0x9d1c0cd1e4340000`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x9d1c0cd1e4340000` and is now `0xb8`. `rip` was `0x7ff787d114f4` and is now `0x7ff787d114f7`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 80, line 131: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff787d114f7 <main+50>:    call   0x7ff787d114a5 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114a5     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114fc    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d114fc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d114f7` and is now `0x7ff787d114a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `fc 14 d1 87 f7 7f 00 00`. As a number that is `0x7ff787d114fc`.

#### Step 34 of 80, line 97: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a5 <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114a6     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 184 (in hex `0xb8`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d114a5` and is now `0x7ff787d114a6`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b8 00 00 00 00 00 00 00`. As a number that is 184 (in hex `0xb8`).

#### Step 35 of 80, line 98: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a6 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114aa     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff787d114a6` and is now `0x7ff787d114aa`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 80, line 99: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff787d114aa <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114ad     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 184 (in hex `0xb8`). The same number was already there, so nothing looks different, but the copy did happen. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff787d114aa` and is now `0x7ff787d114ad`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 80, line 100: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff787d114ad <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xbc               188                    r8  0x5ff6a8           6289064              * rip    0x7ff787d114b2     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x0000000000000000
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff787d114ad` and is now `0x7ff787d114b2`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 80, line 101: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff787d114b2 <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff787d128e0 <WaitForSingleObject>
(gdb) nexti
[Thread 8772.0x7e8 exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff787d114b7     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xbc` and is now `0x0`. `rcx` was `0xb8` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ff6a8` and is now `0x5ffd78`. `rip` was `0x7ff787d114b2` and is now `0x7ff787d114b7`. The instruction is 5 bytes long (`e8 29 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 80, line 102: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff787d114b7 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff787d114ba     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xb8               184                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 184 (in hex `0xb8`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xb8`. `rip` was `0x7ff787d114b7` and is now `0x7ff787d114ba`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 80, line 103: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff787d114ba <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff787d12940 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff787d114bf     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xb8` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff787d114ba` and is now `0x7ff787d114bf`. The instruction is 5 bytes long (`e8 81 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 80, line 105: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114bf <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114c3     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b8    0x00007ff787d114fc
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff787d114bf` and is now `0x7ff787d114c3`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 42 of 80, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114c3 <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114c4     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d114fc    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 184 (in hex `0xb8`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d114c3` and is now `0x7ff787d114c4`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b8 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 80, line 107: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d114c4 <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114fc     <main+55>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d114fc`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d114c4` and is now `0x7ff787d114fc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `fc 14 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 80, line 132: `mov rcx, r12`

*load the second name*

```text
(gdb) x/i $rip
=> 0x7ff787d114fc <main+55>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114ff     <main+58>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is 188 (in hex `0xbc`). Before, `rcx` held `0x7ffd189765d4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0xbc`. `rip` was `0x7ff787d114fc` and is now `0x7ff787d114ff`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 80, line 133: `call Wait_For`

*wait for its end*

```text
(gdb) x/i $rip
=> 0x7ff787d114ff <main+58>:    call   0x7ff787d114a5 <Wait_For.Wait_For_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114a5     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d11504    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d11504`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Wait_For`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d114ff` and is now `0x7ff787d114a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `04 15 d1 87 f7 7f 00 00`. As a number that is `0x7ff787d11504`.

#### Step 46 of 80, line 97: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a5 <Wait_For.Wait_For_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114a6     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 184 (in hex `0xb8`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d114a5` and is now `0x7ff787d114a6`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b8 00 00 00 00 00 00 00`. As a number that is 184 (in hex `0xb8`).

#### Step 47 of 80, line 98: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114a6 <Wait_For.Wait_For_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114aa     <Wait_For.Wait_For_…
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff787d114a6` and is now `0x7ff787d114aa`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 80, line 99: `mov rbx, rcx`

*keep the name*

```text
(gdb) x/i $rip
=> 0x7ff787d114aa <Wait_For.Wait_For_Push_Registers+5>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114ad     <Wait_For.Wait_For_…
* rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is 188 (in hex `0xbc`). Before, `rbx` held 184 (in hex `0xb8`). That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0xb8` and is now `0xbc`. `rip` was `0x7ff787d114aa` and is now `0x7ff787d114ad`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 80, line 100: `mov edx, FOREVER`

*wait as long as necessary*

```text
(gdb) x/i $rip
=> 0x7ff787d114ad <Wait_For.Wait_For_Push_Registers+8>:    mov    edx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114b2     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000b8    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000b8
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff787d114ad` and is now `0x7ff787d114b2`. The instruction is 5 bytes long (`ba ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 80, line 101: `call WaitForSingleObject`

*wait*

```text
(gdb) x/i $rip
=> 0x7ff787d114b2 <Wait_For.Wait_For_Push_Registers+13>:    call   0x7ff787d128e0 <WaitForSingleObject>
(gdb) nexti
[Thread 8772.0xe8c exited with code 0]
(gdb) info registers
* rax 0x0                0                    * r8  0x5ffd78           6290808              * rip    0x7ff787d114b7     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd18976474     140725016028276        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `WaitForSingleObject`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0xbc` and is now `0x7ffd18976474`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x5ffde8` and is now `0x5ffd78`. `rip` was `0x7ff787d114b2` and is now `0x7ff787d114b7`. The instruction is 5 bytes long (`e8 29 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 80, line 102: `mov rcx, rbx`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff787d114b7 <Wait_For.Wait_For_Push_Registers+18>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffd78           6290808              * rip    0x7ff787d114ba     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xbc               188                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 188 (in hex `0xbc`). Before, `rcx` held `0x7ffd18976474`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd18976474` and is now `0xbc`. `rip` was `0x7ff787d114b7` and is now `0x7ff787d114ba`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 80, line 103: `call CloseHandle`

*nobody needs it any more*

```text
(gdb) x/i $rip
=> 0x7ff787d114ba <Wait_For.Wait_For_Push_Registers+21>:    call   0x7ff787d12940 <CloseHandle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff787d114bf     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000000000bc    0x00000000005ffe90
0x5ffe30:    0x0000000000000000    0x00000000000000bc
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `CloseHandle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0xbc` and is now `0x7ffd189765d4`. `r8` was `0x5ffd78` and is now `0x5ffde8`. `rip` was `0x7ff787d114ba` and is now `0x7ff787d114bf`. The instruction is 5 bytes long (`e8 81 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 80, line 105: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114bf <Wait_For.Wait_For_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114c3     <Wait_For.Wait_For_…
  rbx 0xbc               188                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00000000000000b8    0x00007ff787d11504
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff787d114bf` and is now `0x7ff787d114c3`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 80, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d114c3 <Wait_For.Wait_For_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d114c4     <Wait_For.Wait_For_…
* rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d11504    0x00007ff787d17040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 184 (in hex `0xb8`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0xbc` and is now `0xb8`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d114c3` and is now `0x7ff787d114c4`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `b8 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 80, line 107: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d114c4 <Wait_For.Wait_For_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d11504     <main+63>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189765d4     140725016028628        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d11504`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d114c4` and is now `0x7ff787d11504`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `04 15 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 80, line 134: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff787d11504 <main+63>:    lea    rcx,[rip+0x1b05]        # 0x7ff787d13010 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d1150b     <main+70>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff787d13010     140701112283152        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff787d13010` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189765d4` and is now `0x7ff787d13010`. `rip` was `0x7ff787d11504` and is now `0x7ff787d1150b`. The instruction is 7 bytes long (`48 8d 0d 05 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 80, line 135: `mov rdx, [Sums]`

*load the first sum*

```text
(gdb) x/i $rip
=> 0x7ff787d1150b <main+70>:    mov    rdx,QWORD PTR [rip+0x1aee]        # 0x7ff787d13000 <__data_start__>
(gdb) x/8xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d11512     <main+77>
  rbx 0xb8               184                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff787d13010     140701112283152        r10 0x0                0                      cs     0x33               51
* rdx 0x746a4ae6e0       499999500000           r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/8xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff787d13000`. That is the place that we call `Sums`. It copies 8 bytes from the memory at `[Sums]` into `rdx`. The number is `0x746a4ae6e0`. Before, `rdx` held `0`. That old number is gone now. The memory at `[Sums]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x746a4ae6e0`. `rip` was `0x7ff787d1150b` and is now `0x7ff787d11512`. The instruction is 7 bytes long (`48 8b 15 ee 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff787d13000` (`Sums`): `e0 e6 4a 6a 74 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x746a4ae6e0`.

#### Step 58 of 80, line 136: `add rdx, [Sums+8]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff787d11512 <main+77>:    add    rdx,QWORD PTR [rip+0x1aef]        # 0x7ff787d13008 <__data_start__+8>
(gdb) x/8xb 0x7ff787d13008
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff787d11519     <main+84>
  rbx 0xb8               184                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x7ff787d13010     140701112283152        r10 0x0                0                      cs     0x33               51
* rdx 0x1d1a93addc0      1999999000000          r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/8xb 0x7ff787d13008
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff787d13008`. That is the place that we call `Sums+8`. `rdx` held `0x746a4ae6e0`. The memory at `[Sums+8]` holds `0x15d3eeff6e0`. The processor calculates 0x746a4ae6e0 + 0x15d3eeff6e0 = 0x1d1a93addc0 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x746a4ae6e0` and is now `0x1d1a93addc0`. `rip` was `0x7ff787d11512` and is now `0x7ff787d11519`. The instruction is 7 bytes long (`48 03 15 ef 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff787d13008` (`Sums+8`): `e0 f6 ef 3e 5d 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x15d3eeff6e0`.

#### Step 59 of 80, line 137: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff787d11519 <main+84>:    call   0x7ff787d12680 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d1151e     <main.main_Pop_Regi…
  rbx 0xb8               184                  * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa63           6290019                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x000001d1a93addc0
0x5ffe60:    0x00000000005ffde8    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x12`. `rcx` was `0x7ff787d13010` and is now `0x5ffda0`. `rdx` was `0x1d1a93addc0` and is now `0x10000`. `r8` was `0x5ffde8` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa63`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff787d11519` and is now `0x7ff787d1151e`. The instruction is 5 bytes long (`e8 62 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 80, line 139: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff787d1151e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d11520     <main.main_Pop_Regi…
  rbx 0xb8               184                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa63           6290019                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d17040    0x000001d1a93addc0
0x5ffe60:    0x00000000005ffde8    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x7ff787d1151e` and is now `0x7ff787d11520`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 80, line 140: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d11520 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d11524     <main.main_Pop_Regi…
  rbx 0xb8               184                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa63           6290019                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xbc               188                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff787d17040
0x5ffe88:    0x00007ff787d110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d11530    0x00000000005ffedc
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff787d11520` and is now `0x7ff787d11524`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 80, line 141: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d11524 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d11526     <main.main_Pop_Regi…
  rbx 0xb8               184                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa63           6290019                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff787d17040    0x00007ff787d110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d11530
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xbc` and is now `0x1`. `rip` was `0x7ff787d11524` and is now `0x7ff787d11526`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 80, line 142: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d11526 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d11527     <main.main_Pop_Regi…
* rbx 0x7ff787d17040     140701112299584        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa63           6290019                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff787d110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d11530    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff787d17040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xb8` and is now `0x7ff787d17040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff787d11526` and is now `0x7ff787d11527`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 80, line 143: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff787d11527 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d110c9     <__tmainCRTStartup+…
  rbx 0x7ff787d17040     140701112299584        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa63           6290019                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e8810           7243792                es     0x2b               43
  rbp 0x7ff787d17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6ebe20           7257632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d11530
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0xe0    0xe6    0x4a    0x6a    0x74    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0xe0    0xf6    0xef    0x3e    0x5d    0x01    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff787d11527` and is now `0x7ff787d110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d1 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**Once more from the start.** Some lines run only when somebody else calls them, for example the system. Start the program again, and answer `y` if `gdb` asks. It stops at `main`. Then let it run to such a line:

```powershell
(gdb) run
(gdb) tbreak *main-117
(gdb) continue
```

#### Step 65 of 80, line 50: `mov r11d, ecx`

*keep the number of the half*

```text
(gdb) x/i $rip
=> 0x7ff787d11450 <Work.Work_Start>:    mov    r11d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d11450     140701112276048        r8  0x1                1                    * rip    0x7ff787d11453     <Work.Work_Start+3>
  rbx 0x0                0                      r9  0x7ff787d11450     140701112276048        eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff787d11450     140701112276048      * r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `r11d`. The number is `1`. Before, `r11d` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff787d11450` and is now `0x7ff787d11453`. The instruction is 3 bytes long (`41 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 80, line 51: `imul r10d, ecx, HALF`

*here begins this half*

```text
(gdb) x/i $rip
=> 0x7ff787d11453 <Work.Work_Start+3>:    imul   r10d,ecx,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d11450     140701112276048        r8  0x1                1                    * rip    0x7ff787d1145a     <Work.Work_Start+10>
  rbx 0x0                0                      r9  0x7ff787d11450     140701112276048      * eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 1000000 = 1000000. The result goes into `r10d`.
- **Registers:**  `r10` was `0x0` and is now `0xf4240`. `rip` was `0x7ff787d11453` and is now `0x7ff787d1145a`. The instruction is 7 bytes long (`44 69 d1 40 42 0f 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 80, line 52: `mov r9d, HALF`

*so many numbers*

```text
(gdb) x/i $rip
=> 0x7ff787d1145a <Work.Work_Start+10>:    mov    r9d,0xf4240
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d11450     140701112276048        r8  0x1                1                    * rip    0x7ff787d11460     <Work.Work_Start+16>
  rbx 0x0                0                    * r9  0xf4240            1000000                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It puts the number 1000000 (in hex `0xf4240`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x87d11450`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ff787d11450` and is now `0xf4240`. `rip` was `0x7ff787d1145a` and is now `0x7ff787d11460`. The instruction is 6 bytes long (`41 b9 40 42 0f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 80, line 53: `xor eax, eax`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff787d11460 <Work.Work_Start+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x1                1                    * rip    0x7ff787d11462     <Work.Work_Next>
  rbx 0x0                0                      r9  0xf4240            1000000              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x87d11450`.
- **Registers:**  `rax` was `0x7ff787d11450` and is now `0x0`. `rip` was `0x7ff787d11460` and is now `0x7ff787d11462`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 80, line 55: `add rax, r10`

*add one number*

```text
(gdb) x/i $rip
=> 0x7ff787d11462 <Work.Work_Next>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0xf4240            1000000                r8  0x1                1                    * rip    0x7ff787d11465     <Work.Work_Next+3>
  rbx 0x0                0                      r9  0xf4240            1000000              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4240            1000000                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rax` held `0`. `r10` holds 1000000 (in hex `0xf4240`). The processor calculates 0 + 1000000 = 1000000 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0xf4240`. `rip` was `0x7ff787d11462` and is now `0x7ff787d11465`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 80, line 56: `inc r10d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff787d11465 <Work.Work_Next+3>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0xf4240            1000000                r8  0x1                1                    * rip    0x7ff787d11468     <Work.Work_Next+6>
  rbx 0x0                0                      r9  0xf4240            1000000              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0xf4241            1000001                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `r10d` held 1000000 (in hex `0xf4240`). `inc` adds 1, and now it holds 1000001 (in hex `0xf4241`).
- **Registers:**  `r10` was `0xf4240` and is now `0xf4241`. `rip` was `0x7ff787d11465` and is now `0x7ff787d11468`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 80, line 57: `dec r9d`

*one number less*

```text
(gdb) x/i $rip
=> 0x7ff787d11468 <Work.Work_Next+6>:    dec    r9d
(gdb) stepi
(gdb) info registers
  rax 0xf4240            1000000                r8  0x1                1                    * rip    0x7ff787d1146b     <Work.Work_Next+9>
  rbx 0x0                0                    * r9  0xf423f            999999               * eflags 0x216              [ PF AF IF ]
  rcx 0x1                1                      r10 0xf4241            1000001                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `r9d` held 1000000 (in hex `0xf4240`). `dec` subtracts 1, and now it holds 999999 (in hex `0xf423f`).
- **Registers:**  `r9` was `0xf4240` and is now `0xf423f`. `rip` was `0x7ff787d11468` and is now `0x7ff787d1146b`. The instruction is 3 bytes long (`41 ff c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 80, line 58: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff787d1146b <Work.Work_Next+9>:    jne    0x7ff787d11462 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0xf4240            1000000                r8  0x1                1                    * rip    0x7ff787d11462     <Work.Work_Next>
  rbx 0x0                0                      r9  0xf423f            999999                 eflags 0x216              [ PF AF IF ]
  rcx 0x1                1                      r10 0xf4241            1000001                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d1146b` and is now `0x7ff787d11462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 80, line 55: `add rax, r10`

*add one number*

```text
(gdb) x/i $rip
=> 0x7ff787d11462 <Work.Work_Next>:    add    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x1e8481           2000001                r8  0x1                1                    * rip    0x7ff787d11465     <Work.Work_Next+3>
  rbx 0x0                0                      r9  0xf423f            999999               * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf4241            1000001                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `rax` held 1000000 (in hex `0xf4240`). `r10` holds 1000001 (in hex `0xf4241`). The processor calculates 1000000 + 1000001 = 2000001 and puts the result into `rax`.
- **Registers:**  `rax` was `0xf4240` and is now `0x1e8481`. `rip` was `0x7ff787d11462` and is now `0x7ff787d11465`. The instruction is 3 bytes long (`4c 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 80, line 56: `inc r10d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff787d11465 <Work.Work_Next+3>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1e8481           2000001                r8  0x1                1                    * rip    0x7ff787d11468     <Work.Work_Next+6>
  rbx 0x0                0                      r9  0xf423f            999999                 eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0xf4242            1000002                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `r10d` held 1000001 (in hex `0xf4241`). `inc` adds 1, and now it holds 1000002 (in hex `0xf4242`).
- **Registers:**  `r10` was `0xf4241` and is now `0xf4242`. `rip` was `0x7ff787d11465` and is now `0x7ff787d11468`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 80, line 57: `dec r9d`

*one number less*

```text
(gdb) x/i $rip
=> 0x7ff787d11468 <Work.Work_Next+6>:    dec    r9d
(gdb) stepi
(gdb) info registers
  rax 0x1e8481           2000001                r8  0x1                1                    * rip    0x7ff787d1146b     <Work.Work_Next+9>
  rbx 0x0                0                    * r9  0xf423e            999998               * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4242            1000002                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `r9d` held 999999 (in hex `0xf423f`). `dec` subtracts 1, and now it holds 999998 (in hex `0xf423e`).
- **Registers:**  `r9` was `0xf423f` and is now `0xf423e`. `rip` was `0x7ff787d11468` and is now `0x7ff787d1146b`. The instruction is 3 bytes long (`41 ff c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 80, line 58: `jnz .Work_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff787d1146b <Work.Work_Next+9>:    jne    0x7ff787d11462 <Work.Work_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1e8481           2000001                r8  0x1                1                    * rip    0x7ff787d11462     <Work.Work_Next>
  rbx 0x0                0                      r9  0xf423e            999998                 eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4242            1000002                cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x1                1                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xedff58           0xedff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xedff58:    0x00007ffd17d5dda7    0x0000000000000000
0xedff68:    0x0000000000000000    0x0000000000000000
0xedff78:    0x0000000000000000    0x0000000000000000
0xedff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Work_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d1146b` and is now `0x7ff787d11462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-88
(gdb) continue
```

#### Step 77 of 80, line 59: `lea r10, [Sums]`

*load address of the sums*

```text
(gdb) x/i $rip
=> 0x7ff787d1146d <Work.Work_Next+11>:    lea    r10,[rip+0x1b8c]        # 0x7ff787d13000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x746a4ae6e0       499999500000           r8  0x0                0                    * rip    0x7ff787d11474     <Work.Work_Next+18>
  rbx 0x0                0                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0x7ff787d13000     140701112283136        cs     0x33               51
  rdx 0x7ff787d11450     140701112276048        r11 0x0                0                      ss     0x2b               43
  rsi 0x0                0                      r12 0x0                0                      ds     0x2b               43
  rdi 0x0                0                      r13 0x0                0                      es     0x2b               43
  rbp 0x0                0x0                    r14 0x0                0                      fs     0x53               83
  rsp 0xcdff58           0xcdff58               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0xcdff58:    0x00007ffd17d5dda7    0x0000000000000000
0xcdff68:    0x0000000000000000    0x0000000000000000
0xcdff78:    0x0000000000000000    0x0000000000000000
0xcdff88:    0x00007ffd188d9c6c    0x0000000000000000
(gdb) x/26xb 0x7ff787d13000
0x7ff787d13000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13008 <__data_start__+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff787d13010 <Text>:    0x73    0x75    0x6d    0x20    0x25    0x6c    0x6c    0x64
0x7ff787d13018 <Text+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff787d13000` goes into `r10`. This is the address of `Sums`.
- **Registers:**  `r10` was `0xf4240` and is now `0x7ff787d13000`. `rip` was `0x7ff787d1146d` and is now `0x7ff787d11474`. The instruction is 7 bytes long (`4c 8d 15 8c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 8 to 101 of the 101 steps of `door`.** You find all of them in the extra book [45-threads.pdf](../textbook/steps/45-threads.pdf).

**This page shows the steps 1 to 77 of the 80 steps of `halves`.** You find all of them in the extra book [45-threads.pdf](../textbook/steps/45-threads.pdf).

---

## More Programs

The extra book [45-threads.pdf](../textbook/steps/45-threads.pdf) shows the steps of the other programs of this chapter, too: `broken` (43), `fixed` (43), `loading` (70), `order` (43), `thirds` (109).

[Back to Week 64](WEEK064.md)
