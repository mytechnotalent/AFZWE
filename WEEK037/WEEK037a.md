# Week 37a: Every Line and Every Step in GDB

This is the second notebook of [Week 37](WEEK037.md), *Frames: The Chain, Pointers to Local Variables and Buffer Overflow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 36a](../WEEK036/WEEK036a.md) has stopped. There you also find the source code of `chain`, and the way into `gdb`.

#### Step 20 of 53, line 53: `sub r8, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x7ff7b633146e <Show_Chain.Show_Chain_Next+10>:    sub    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352      * r8  0x70               112                  * rip    0x7ff7b6331471     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0xede1f18d4c4      16347167249604         cs     0x33               51
  rdx 0x6cdef0           7134960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r8` held 6291072 (in hex `0x5ffe80`). `rbx` holds 6290960 (in hex `0x5ffe10`). The processor calculates 6291072 − 6290960 = 112 and puts the result into `r8`.
- **Registers:**  `r8` was `0x5ffe80` and is now `0x70`. `rip` was `0x7ff7b633146e` and is now `0x7ff7b6331471`. The instruction is 3 bytes long (`49 29 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 53, line 54: `mov edx, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x7ff7b6331471 <Show_Chain.Show_Chain_Next+13>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b6337170     140701890474352        r8  0x70               112                  * rip    0x7ff7b6331474     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960                r9  0x6d36f8           7157496                eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0xede1f18d4c4      16347167249604         cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006cde70    0x0000000000000000
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `3`. Before, `edx` held `0x6cdef0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6cdef0` and is now `0x3`. `rip` was `0x7ff7b6331471` and is now `0x7ff7b6331474`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 53, line 55: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7b6331474 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff7b6332600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2d               45                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331479     <Show_Chain.Show_Ch…
  rbx 0x5ffe10           6290960              * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd30           6290736              * r10 0x5ff9fd           6289917                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 45 (in hex `0x2d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7b6337170` and is now `0x2d`. `rcx` was `0x7ff7b6333000` and is now `0x5ffd30`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x70` and is now `0x7ffffffffffffffc`. `r9` was `0x6d36f8` and is now `0x2042`. `r10` was `0xede1f18d4c4` and is now `0x5ff9fd`. `r11` was `0x5ffe88` and is now `0x5ffc30`. `rip` was `0x7ff7b6331474` and is now `0x7ff7b6331479`. The instruction is 5 bytes long (`e8 87 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 53, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x7ff7b6331479 <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x5ffe10
0x5ffe10:    0x40    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147c     <Show_Chain.Show_Ch…
* rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/8xb 0x5ffe10
0x5ffe10:    0x40    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6290960 (in hex `0x5ffe10`). That is the address: `0x5ffe10`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is 6291008 (in hex `0x5ffe40`). Before, `rbx` held `0x5ffe10`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x5ffe10` and is now `0x5ffe40`. `rip` was `0x7ff7b6331479` and is now `0x7ff7b633147c`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe10`: `40 fe 5f 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6291008 (in hex `0x5ffe40`).

#### Step 24 of 53, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x7ff7b633147c <Show_Chain.Show_Chain_Next+24>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147f     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                   * r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x7ff7b633147c` and is now `0x7ff7b633147f`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 53, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x7ff7b633147f <Show_Chain.Show_Chain_Next+27>:    jne    0x7ff7b6331464 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331464     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b633147f` and is now `0x7ff7b6331464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 53, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b6331464 <Show_Chain.Show_Chain_Next>:    lea    rcx,[rip+0x1b95]        # 0x7ff7b6333000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633146b     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b6333000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd30` and is now `0x7ff7b6333000`. `rip` was `0x7ff7b6331464` and is now `0x7ff7b633146b`. The instruction is 7 bytes long (`48 8d 0d 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 53, line 52: `mov r8, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x7ff7b633146b <Show_Chain.Show_Chain_Next+7>:    mov    r8,r12
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x5ffe80           6291072              * rip    0x7ff7b633146e     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `r8`. The number is 6291072 (in hex `0x5ffe80`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5ffe80`. `rip` was `0x7ff7b633146b` and is now `0x7ff7b633146e`. The instruction is 3 bytes long (`4d 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 53, line 53: `sub r8, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x7ff7b633146e <Show_Chain.Show_Chain_Next+10>:    sub    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                   * r8  0x40               64                   * rip    0x7ff7b6331471     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fd           6289917                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r8` held 6291072 (in hex `0x5ffe80`). `rbx` holds 6291008 (in hex `0x5ffe40`). The processor calculates 6291072 − 6291008 = 64 and puts the result into `r8`.
- **Registers:**  `r8` was `0x5ffe80` and is now `0x40`. `rip` was `0x7ff7b633146e` and is now `0x7ff7b6331471`. The instruction is 3 bytes long (`49 29 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 53, line 54: `mov edx, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x7ff7b6331471 <Show_Chain.Show_Chain_Next+13>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2d               45                     r8  0x40               64                   * rip    0x7ff7b6331474     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fd           6289917                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000003
0x5ffdf0:    0x0000000000000070    0x00000000006d36f8
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff7b6331471` and is now `0x7ff7b6331474`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 53, line 55: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7b6331474 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff7b6332600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2c               44                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331479     <Show_Chain.Show_Ch…
  rbx 0x5ffe40           6291008                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd30           6290736              * r10 0x5ff9fe           6289918                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 44 (in hex `0x2c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2d` and is now `0x2c`. `rcx` was `0x7ff7b6333000` and is now `0x5ffd30`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x40` and is now `0x7ffffffffffffffc`. `r10` was `0x5ff9fd` and is now `0x5ff9fe`. `rip` was `0x7ff7b6331474` and is now `0x7ff7b6331479`. The instruction is 5 bytes long (`e8 87 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 53, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x7ff7b6331479 <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x5ffe40
0x5ffe40:    0x80    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147c     <Show_Chain.Show_Ch…
* rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/8xb 0x5ffe40
0x5ffe40:    0x80    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6291008 (in hex `0x5ffe40`). That is the address: `0x5ffe40`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is 6291072 (in hex `0x5ffe80`). Before, `rbx` held `0x5ffe40`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x5ffe40` and is now `0x5ffe80`. `rip` was `0x7ff7b6331479` and is now `0x7ff7b633147c`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe40`: `80 fe 5f 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6291072 (in hex `0x5ffe80`).

#### Step 32 of 53, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x7ff7b633147c <Show_Chain.Show_Chain_Next+24>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147f     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r13` was `0x2` and is now `0x1`. `rip` was `0x7ff7b633147c` and is now `0x7ff7b633147f`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 53, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x7ff7b633147f <Show_Chain.Show_Chain_Next+27>:    jne    0x7ff7b6331464 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331464     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Chain_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b633147f` and is now `0x7ff7b6331464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 53, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b6331464 <Show_Chain.Show_Chain_Next>:    lea    rcx,[rip+0x1b95]        # 0x7ff7b6333000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633146b     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b6333000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd30` and is now `0x7ff7b6333000`. `rip` was `0x7ff7b6331464` and is now `0x7ff7b633146b`. The instruction is 7 bytes long (`48 8d 0d 95 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 53, line 52: `mov r8, r12`

*load the first frame*

```text
(gdb) x/i $rip
=> 0x7ff7b633146b <Show_Chain.Show_Chain_Next+7>:    mov    r8,r12
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                   * r8  0x5ffe80           6291072              * rip    0x7ff7b633146e     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 8 bytes from `r12` into `r8`. The number is 6291072 (in hex `0x5ffe80`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5ffe80`. `rip` was `0x7ff7b633146b` and is now `0x7ff7b633146e`. The instruction is 3 bytes long (`4d 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 53, line 53: `sub r8, rbx`

*how far below is this one?*

```text
(gdb) x/i $rip
=> 0x7ff7b633146e <Show_Chain.Show_Chain_Next+10>:    sub    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                   * r8  0x0                0                    * rip    0x7ff7b6331471     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fe           6289918                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r8` held 6291072 (in hex `0x5ffe80`). `rbx` holds 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 6291072 = 0 and puts the result into `r8`.
- **Registers:**  `r8` was `0x5ffe80` and is now `0x0`. `rip` was `0x7ff7b633146e` and is now `0x7ff7b6331471`. The instruction is 3 bytes long (`49 29 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 53, line 54: `mov edx, r13d`

*load its number*

```text
(gdb) x/i $rip
=> 0x7ff7b6331471 <Show_Chain.Show_Chain_Next+13>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x0                0                    * rip    0x7ff7b6331474     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b6333000     140701890457600        r10 0x5ff9fe           6289918                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000002
0x5ffdf0:    0x0000000000000040    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7b6331471` and is now `0x7ff7b6331474`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 53, line 55: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7b6331474 <Show_Chain.Show_Chain_Next+16>:    call   0x7ff7b6332600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2b               43                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331479     <Show_Chain.Show_Ch…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd30           6290736              * r10 0x5ff9ff           6289919                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000001
0x5ffdf0:    0x0000000000000000    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2c` and is now `0x2b`. `rcx` was `0x7ff7b6333000` and is now `0x5ffd30`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x5ff9fe` and is now `0x5ff9ff`. `rip` was `0x7ff7b6331474` and is now `0x7ff7b6331479`. The instruction is 5 bytes long (`e8 87 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 53, line 56: `mov rbx, [rbx]`

*go to the frame of the caller*

```text
(gdb) x/i $rip
=> 0x7ff7b6331479 <Show_Chain.Show_Chain_Next+21>:    mov    rbx,QWORD PTR [rbx]
(gdb) x/8xb 0x5ffe80
0x5ffe80:    0x48    0x70    0x33    0xb6    0xf7    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147c     <Show_Chain.Show_Ch…
* rbx 0x7ff7b6337048     140701890474056        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000001
0x5ffdf0:    0x0000000000000000    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/8xb 0x5ffe80
0x5ffe80:    0x48    0x70    0x33    0xb6    0xf7    0x7f    0x00    0x00
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 6291072 (in hex `0x5ffe80`). That is the address: `0x5ffe80`. It copies 8 bytes from the memory at `[rbx]` into `rbx`. The number is `0x7ff7b6337048`. Before, `rbx` held `0x5ffe80`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x5ffe80` and is now `0x7ff7b6337048`. `rip` was `0x7ff7b6331479` and is now `0x7ff7b633147c`. The instruction is 3 bytes long (`48 8b 1b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe80`: `48 70 33 b6 f7 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff7b6337048`.

#### Step 40 of 53, line 57: `dec r13d`

*it has a smaller number*

```text
(gdb) x/i $rip
=> 0x7ff7b633147c <Show_Chain.Show_Chain_Next+24>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b633147f     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337048     140701890474056        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000001
0x5ffdf0:    0x0000000000000000    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `r13d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x7ff7b633147c` and is now `0x7ff7b633147f`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 53, line 58: `jnz .Show_Chain_Next`

*repeat for all three*

```text
(gdb) x/i $rip
=> 0x7ff7b633147f <Show_Chain.Show_Chain_Next+27>:    jne    0x7ff7b6331464 <Show_Chain.Show_Chain_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331481     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337048     140701890474056        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe50    0x0000000000000001
0x5ffdf0:    0x0000000000000000    0x0000000000002042
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b633147f` and is now `0x7ff7b6331481`. The instruction is 2 bytes long (`75 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 53, line 60: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331481 <Show_Chain.Show_Chain_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331485     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337048     140701890474056        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00000000006cdef0    0x00007ff7b6337040
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held 6290912 (in hex `0x5ffde0`). The processor calculates 6290912 + 32 = 6290944 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffde0` and is now `0x5ffe00`. `rip` was `0x7ff7b6331481` and is now `0x7ff7b6331485`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 53, line 61: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331485 <Show_Chain.Show_Chain_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331487     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337048     140701890474056        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                   * r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x00007ff7b6337040    0x00000000005ffe40
0x5ffe18:    0x00007ff7b6331497    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x00000000005ffe80
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7134960 (in hex `0x6cdef0`). Then `rsp` becomes 8 larger: `0x5ffe00` becomes `0x5ffe08`.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe08`. `r13` was `0x0` and is now `0x6cdef0`. `rip` was `0x7ff7b6331485` and is now `0x7ff7b6331487`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe00`. There stood `f0 de 6c 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 53, line 62: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331487 <Show_Chain.Show_Chain_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331488     <Show_Chain.Show_Ch…
* rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe10           0x5ffe10               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00000000005ffe40    0x00007ff7b6331497
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7b6337040`. Then `rsp` becomes 8 larger: `0x5ffe08` becomes `0x5ffe10`.
- **Registers:**  `rbx` was `0x7ff7b6337048` and is now `0x7ff7b6337040`. `rsp` was `0x5ffe08` and is now `0x5ffe10`. `rip` was `0x7ff7b6331487` and is now `0x7ff7b6331488`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `40 70 33 b6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 53, line 63: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b6331488 <Show_Chain.Show_Chain_Pop_Registers+7>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331489     <Show_Chain.Show_Ch…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff7b6331497    0x00000000005ffe90
0x5ffe28:    0x00000000005ffe90    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe90    0x00000000005ffe80
0x5ffe48:    0x00007ff7b63314ab    0x00007ff7b6337040
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: 6291008 (in hex `0x5ffe40`). Then `rsp` becomes 8 larger: `0x5ffe10` becomes `0x5ffe18`.
- **Registers:**  `rbp` was `0x5ffe10` and is now `0x5ffe40`. `rsp` was `0x5ffe10` and is now `0x5ffe18`. `rip` was `0x7ff7b6331488` and is now `0x7ff7b6331489`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe10`. There stood `40 fe 5f 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 53, line 64: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b6331489 <Show_Chain.Show_Chain_Pop_Registers+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331497     <Middle.Middle_Pop_…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00000000005ffe80    0x00007ff7b63314ab
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b6331497`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff7b6331489` and is now `0x7ff7b6331497`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `97 14 33 b6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 53, line 82: `leave`

*release the room and pop rbp*

```text
(gdb) x/i $rip
=> 0x7ff7b6331497 <Middle.Middle_Pop_Registers>:    leave
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b6331498     <Middle.Middle_Pop_…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b63314ab    0x00007ff7b6337040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7b6337048
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the frame down in two moves. First `rsp` gets the number of `rbp`, so all places of this function are given back. Then the old `rbp` is taken from the stack.
- **Registers:**  `rbp` was `0x5ffe40` and is now `0x5ffe80`. `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7b6331497` and is now `0x7ff7b6331498`. The instruction is 1 byte long (`c9`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the 8 bytes at `0x5ffe40`, where `rbp` pointed: `80 fe 5f 00 00 00 00 00`. That is the old `rbp`.

#### Step 48 of 53, line 83: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b6331498 <Middle.Middle_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63314ab     <main.main_Pop_Regi…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b63314ab`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7b6331498` and is now `0x7ff7b63314ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `ab 14 33 b6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 53, line 103: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7b63314ab <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63314ad     <main.main_Pop_Regi…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b6337040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 43 (in hex `0x2b`).
- **Registers:**  `rax` was `0x2b` and is now `0x0`. `rip` was `0x7ff7b63314ab` and is now `0x7ff7b63314ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 53, line 104: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b63314ad <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63314b1     <main.main_Pop_Regi…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x5ffe80           6291072                ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7b6337048
0x5ffe88:    0x00007ff7b63310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b63314c0    0x00000000005ffedc
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff7b63314ad` and is now `0x7ff7b63314b1`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 53, line 105: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b63314b1 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63314b3     <main.main_Pop_Regi…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b6337048    0x00007ff7b63310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b63314c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x5ffe80` and is now `0x1`. `rip` was `0x7ff7b63314b1` and is now `0x7ff7b63314b3`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 53, line 106: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b63314b3 <main.main_Pop_Registers+8>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63314b4     <main.main_Pop_Regi…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
* rbp 0x7ff7b6337048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7b63310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b63314c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff7b6337048`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbp` was `0x5ffe80` and is now `0x7ff7b6337048`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7b63314b3` and is now `0x7ff7b63314b4`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `48 70 33 b6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 53, line 107: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7b63314b4 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b63310c9     <__tmainCRTStartup+…
  rbx 0x7ff7b6337040     140701890474048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6cdef0           7134960                es     0x2b               43
  rbp 0x7ff7b6337048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6cde70           7134832                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b63314c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7b6333000
0x7ff7b6333000 <__data_start__>:    0x66    0x72    0x61    0x6d    0x65    0x20    0x25    0x64
0x7ff7b6333008 <__data_start__+8>:    0x20    0x62    0x65    0x67    0x69    0x6e    0x73    0x20
0x7ff7b6333010 <__data_start__+16>:    0x25    0x6c    0x6c    0x64    0x20    0x62    0x79    0x74
0x7ff7b6333018 <__data_start__+24>:    0x65    0x73    0x20    0x62    0x65    0x6c    0x6f    0x77
0x7ff7b6333020 <__data_start__+32>:    0x20    0x74    0x68    0x65    0x20    0x66    0x69    0x72
0x7ff7b6333028 <__data_start__+40>:    0x73    0x74    0x20    0x6f    0x6e    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b63310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7b63314b4` and is now `0x7ff7b63310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 33 b6 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `trample.asm`: the source code

```nasm
;
; FILE: trample.asm
;
; DESCRIPTION:
; A list that grows over its neighbor.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; numbers to write, room is for 4

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "door before %d, door after %d", 10, 0              ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes five numbers into a list with room for four.
;
; @details The list lies at rbp-32, and the door behind it at rbp-16.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 64                                             ; room for the frame and printf
.main_Prepare:
  mov       dword [rbp-16], 0                                   ; the door is closed
  mov       eax, [rbp-16]                                       ; load the door
  mov       [rbp-12], eax                                       ; remember how it was
  mov       ecx, 0                                              ; begin with the first place
.main_Next:
  mov       dword [rbp-32+rcx*4], 1                             ; write one number
  inc       ecx                                                 ; go to the next place
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all numbers
.main_Show:
  mov       edx, [rbp-12]                                       ; load the door from before
  mov       r8d, [rbp-16]                                       ; load the door from now
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                    | **What it does**                                             |
| -------- | ------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                             | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `COUNT equ 5`                               | It gives a number a name: `COUNT` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                                     | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "door before %d, door after %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                     | The function `main` begins here. What it does: Writes five numbers into a list with room for four. |
| 43       | `.main_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbp`                                  | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `mov rbp, rsp`                              | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 46       | `sub rsp, 64`                               | It makes `rsp` 64 smaller. That takes 64 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.main_Prepare:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Prepare`. |
| 48       | `mov dword [rbp-16], 0`                     | It copies the number 0 into the memory at the address in `rbp` minus 16 (4 bytes). The old number there is gone. No flag changes. |
| 49       | `mov eax, [rbp-16]`                         | It goes to the memory at the address in `rbp` minus 16, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `mov [rbp-12], eax`                         | It copies the number in `eax` into the memory at the address in `rbp` minus 12 (4 bytes). The old number there is gone. No flag changes. |
| 51       | `mov ecx, 0`                                | It puts the number 0 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 52       | `.main_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `mov dword [rbp-32+rcx*4], 1`               | It copies the number 1 into the memory at the address in `rbp` minus 32 plus `rcx` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 54       | `inc ecx`                                   | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 55       | `cmp ecx, COUNT`                            | It compares the number in `ecx` (4 bytes) with the number `COUNT` (that is 5). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `jl .main_Next`                             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 57       | `.main_Show:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 58       | `mov edx, [rbp-12]`                         | It goes to the memory at the address in `rbp` minus 12, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `mov r8d, [rbp-16]`                         | It goes to the memory at the address in `rbp` minus 16, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 60       | `lea rcx, [Text]`                           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call printf`                               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 62       | `.main_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 63       | `xor eax, eax`                              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `mov rsp, rbp`                              | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 65       | `pop rbp`                                   | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `trample` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK037
PS> nasm -f win64 trample.asm
PS> gcc trample.obj -o trample.exe
PS> gdb -q .\trample.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7010b1450 in main ()
(gdb) x/i $rip
=> 0x7ff7010b1450 <main>:    push   rbp
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 37 trample
```

#### Step 1 of 35, line 44: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7010b1450 <main>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7010b7170     140698851176816        r8  0x6871e0           6844896              * rip    0x7ff7010b1451     <main+1>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x7ff7010b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7010b7048    0x00007ff7010b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7010b14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7010b7048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7010b1450` and is now `0x7ff7010b1451`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `48 70 0b 01 f7 7f 00 00`. As a number that is `0x7ff7010b7048`.

#### Step 2 of 35, line 45: `mov rbp, rsp`

*the frame begins here*

```text
(gdb) x/i $rip
=> 0x7ff7010b1451 <main+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7010b7170     140698851176816        r8  0x6871e0           6844896              * rip    0x7ff7010b1454     <main+4>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
* rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7010b7048    0x00007ff7010b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7010b14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291072 (in hex `0x5ffe80`). Before, `rbp` held `0x7ff7010b7048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff7010b7048` and is now `0x5ffe80`. `rip` was `0x7ff7010b1451` and is now `0x7ff7010b1454`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 35, line 46: `sub rsp, 64`

*room for the frame and printf*

```text
(gdb) x/i $rip
=> 0x7ff7010b1454 <main+4>:    sub    rsp,0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff7010b7170     140698851176816        r8  0x6871e0           6844896              * rip    0x7ff7010b1458     <main.main_Prepare>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 64 = 6291008 and puts the result into `rsp`. It makes room on the stack: 64 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe40`. `rip` was `0x7ff7010b1454` and is now `0x7ff7010b1458`. The instruction is 4 bytes long (`48 83 ec 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 35, line 48: `mov dword [rbp-16], 0`

*the door is closed*

```text
(gdb) x/i $rip
=> 0x7ff7010b1458 <main.main_Prepare>:    mov    DWORD PTR [rbp-0x10],0x0
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7010b7170     140698851176816        r8  0x6871e0           6844896              * rip    0x7ff7010b145f     <main.main_Prepare+…
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`). It calculates `rbp-0x10` and gets `0x5ffe70`. It puts the number `0` into the memory at `[rbp-16]`. That fills 4 bytes. Before, the memory at `[rbp-16]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b1458` and is now `0x7ff7010b145f`. The instruction is 7 bytes long (`c7 45 f0 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 5 of 35, line 49: `mov eax, [rbp-16]`

*load the door*

```text
(gdb) x/i $rip
=> 0x7ff7010b145f <main.main_Prepare+7>:    mov    eax,DWORD PTR [rbp-0x10]
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1462     <main.main_Prepare+…
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`). It calculates `rbp-0x10` and gets `0x5ffe70`. It copies 4 bytes from the memory at `[rbp-16]` into `eax`. The number is `0`. Before, `eax` held `0x10b7170`. That old number is gone now. The memory at `[rbp-16]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7010b7170` and is now `0x0`. `rip` was `0x7ff7010b145f` and is now `0x7ff7010b1462`. The instruction is 3 bytes long (`8b 45 f0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe70`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 6 of 35, line 50: `mov [rbp-12], eax`

*remember how it was*

```text
(gdb) x/i $rip
=> 0x7ff7010b1462 <main.main_Prepare+10>:    mov    DWORD PTR [rbp-0xc],eax
(gdb) x/4xb 0x5ffe74
0x5ffe74:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1465     <main.main_Prepare+…
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe74
0x5ffe74:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`). It calculates `rbp-0xc` and gets `0x5ffe74`. It copies 4 bytes from `eax` into the memory at `[rbp-12]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7010b1462` and is now `0x7ff7010b1465`. The instruction is 3 bytes long (`89 45 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe74`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 7 of 35, line 51: `mov ecx, 0`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1465 <main.main_Prepare+13>:    mov    ecx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b146a     <main.main_Next>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7010b1465` and is now `0x7ff7010b146a`. The instruction is 5 bytes long (`b9 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 35, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x7ff7010b146a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1472     <main.main_Next+8>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd00000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`) and `rcx` holds `0`. It calculates `rbp+rcx*4-0x20` and gets `0x5ffe60`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0x15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b146a` and is now `0x7ff7010b1472`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 9 of 35, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1472 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1474     <main.main_Next+10>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd00000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff7010b1472` and is now `0x7ff7010b1474`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 35, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7010b1474 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1477     <main.main_Next+13>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd00000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7010b1474` and is now `0x7ff7010b1477`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 35, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x7ff7010b1477 <main.main_Next+13>:    jl     0x7ff7010b146a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b146a     <main.main_Next>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x00007ffd00000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7010b1477` and is now `0x7ff7010b146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 35, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x7ff7010b146a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x5ffe64
0x5ffe64:    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1472     <main.main_Next+8>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe64
0x5ffe64:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`) and `rcx` holds `1`. It calculates `rbp+rcx*4-0x20` and gets `0x5ffe64`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held 32765 (in hex `0x7ffd`). That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b146a` and is now `0x7ff7010b1472`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe64` were `fd 7f 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 13 of 35, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1472 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1474     <main.main_Next+10>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x203              [ CF IF ]
* rcx 0x2                2                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff7010b1472` and is now `0x7ff7010b1474`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 35, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7010b1474 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1477     <main.main_Next+13>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7010b1474` and is now `0x7ff7010b1477`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 35, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x7ff7010b1477 <main.main_Next+13>:    jl     0x7ff7010b146a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b146a     <main.main_Next>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7010b1477` and is now `0x7ff7010b146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 35, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x7ff7010b146a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x5ffe68
0x5ffe68:    0x90    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1472     <main.main_Next+8>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe68
0x5ffe68:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`) and `rcx` holds `2`. It calculates `rbp+rcx*4-0x20` and gets `0x5ffe68`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b146a` and is now `0x7ff7010b1472`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe68` were `90 fe 5f 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 17 of 35, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1472 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1474     <main.main_Next+10>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x207              [ CF PF IF ]
* rcx 0x3                3                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x7ff7010b1472` and is now `0x7ff7010b1474`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 35, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7010b1474 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1477     <main.main_Next+13>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7010b1474` and is now `0x7ff7010b1477`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 35, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x7ff7010b1477 <main.main_Next+13>:    jl     0x7ff7010b146a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b146a     <main.main_Next>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7010b1477` and is now `0x7ff7010b146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 35, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x7ff7010b146a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x5ffe6c
0x5ffe6c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1472     <main.main_Next+8>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe6c
0x5ffe6c:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`) and `rcx` holds `3`. It calculates `rbp+rcx*4-0x20` and gets `0x5ffe6c`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b146a` and is now `0x7ff7010b1472`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe6c` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 21 of 35, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1472 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1474     <main.main_Next+10>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x203              [ CF IF ]
* rcx 0x4                4                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x3` and is now `0x4`. `rip` was `0x7ff7010b1472` and is now `0x7ff7010b1474`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 35, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7010b1474 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1477     <main.main_Next+13>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x4                4                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7010b1474` and is now `0x7ff7010b1477`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 35, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x7ff7010b1477 <main.main_Next+13>:    jl     0x7ff7010b146a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b146a     <main.main_Next>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x4                4                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000000    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7010b1477` and is now `0x7ff7010b146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 35, line 53: `mov dword [rbp-32+rcx*4], 1`

*write one number*

```text
(gdb) x/i $rip
=> 0x7ff7010b146a <main.main_Next>:    mov    DWORD PTR [rbp+rcx*4-0x20],0x1
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1472     <main.main_Next+8>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x4                4                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`) and `rcx` holds `4`. It calculates `rbp+rcx*4-0x20` and gets `0x5ffe70`. It puts the number `1` into the memory at `[rbp-32+rcx*4]`. That fills 4 bytes. Before, the memory at `[rbp-32+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7010b146a` and is now `0x7ff7010b1472`. The instruction is 8 bytes long (`c7 44 8d e0 01 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 25 of 35, line 54: `inc ecx`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7010b1472 <main.main_Next+8>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1474     <main.main_Next+10>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x207              [ CF PF IF ]
* rcx 0x5                5                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x4` and is now `0x5`. `rip` was `0x7ff7010b1472` and is now `0x7ff7010b1474`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 35, line 55: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7010b1474 <main.main_Next+10>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1477     <main.main_Next+13>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7010b1474` and is now `0x7ff7010b1477`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 35, line 56: `jl .main_Next`

*repeat for all numbers*

```text
(gdb) x/i $rip
=> 0x7ff7010b1477 <main.main_Next+13>:    jl     0x7ff7010b146a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b1479     <main.main_Show>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x67def0           6807280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7010b1477` and is now `0x7ff7010b1479`. The instruction is 2 bytes long (`7c f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 35, line 58: `mov edx, [rbp-12]`

*load the door from before*

```text
(gdb) x/i $rip
=> 0x7ff7010b1479 <main.main_Show>:    mov    edx,DWORD PTR [rbp-0xc]
(gdb) x/4xb 0x5ffe74
0x5ffe74:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x6871e0           6844896              * rip    0x7ff7010b147c     <main.main_Show+3>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe74
0x5ffe74:    0x00    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`). It calculates `rbp-0xc` and gets `0x5ffe74`. It copies 4 bytes from the memory at `[rbp-12]` into `edx`. The number is `0`. Before, `edx` held `0x67def0`. That old number is gone now. The memory at `[rbp-12]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x67def0` and is now `0x0`. `rip` was `0x7ff7010b1479` and is now `0x7ff7010b147c`. The instruction is 3 bytes long (`8b 55 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe74`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 29 of 35, line 59: `mov r8d, [rbp-16]`

*load the door from now*

```text
(gdb) x/i $rip
=> 0x7ff7010b147c <main.main_Show+3>:    mov    r8d,DWORD PTR [rbp-0x10]
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x1                1                    * rip    0x7ff7010b1480     <main.main_Show+7>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x01    0x00    0x00    0x00
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbp` holds 6291072 (in hex `0x5ffe80`). It calculates `rbp-0x10` and gets `0x5ffe70`. It copies 4 bytes from the memory at `[rbp-16]` into `r8d`. The number is `1`. Before, `r8d` held `0x6871e0`. That old number is gone now. The memory at `[rbp-16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6871e0` and is now `0x1`. `rip` was `0x7ff7010b147c` and is now `0x7ff7010b1480`. The instruction is 4 bytes long (`44 8b 45 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe70`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 30 of 35, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7010b1480 <main.main_Show+7>:    lea    rcx,[rip+0x1b79]        # 0x7ff7010b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1                1                    * rip    0x7ff7010b1487     <main.main_Show+14>
  rbx 0x7ff7010b7040     140698851176512        r9  0x6836f8           6829816                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7010b3000     140698851160064        r10 0x1beecf1db289     30712490996361         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x00007ffd15f29327
0x5ffe50:    0x00007ff7010b7040    0x0000000000000001
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7010b3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5` and is now `0x7ff7010b3000`. `rip` was `0x7ff7010b1480` and is now `0x7ff7010b1487`. The instruction is 7 bytes long (`48 8d 0d 79 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 35, line 61: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7010b1487 <main.main_Show+14>:    call   0x7ff7010b25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1c               28                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7010b148c     <main.main_Pop_Regi…
  rbx 0x7ff7010b7040     140698851176512      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832              * r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x00000000006836f8
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1c`. `rcx` was `0x7ff7010b3000` and is now `0x5ffd90`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x6836f8` and is now `0x2042`. `r10` was `0x1beecf1db289` and is now `0x5ffa5f`. `r11` was `0x5ffe88` and is now `0x5ffc90`. `rip` was `0x7ff7010b1487` and is now `0x7ff7010b148c`. The instruction is 5 bytes long (`e8 54 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 35, line 63: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7010b148c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7010b148e     <main.main_Pop_Regi…
  rbx 0x7ff7010b7040     140698851176512        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000040    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x00000000006836f8
0x5ffe60:    0x0000000100000001    0x0000000100000001
0x5ffe70:    0x0000000000000001    0x00007ff7010b7040
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x7ff7010b148c` and is now `0x7ff7010b148e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 35, line 64: `mov rsp, rbp`

*release the room*

```text
(gdb) x/i $rip
=> 0x7ff7010b148e <main.main_Pop_Registers+2>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7010b1491     <main.main_Pop_Regi…
  rbx 0x7ff7010b7040     140698851176512        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x5ffe80           0x5ffe80               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7010b7048    0x00007ff7010b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7010b14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291072 (in hex `0x5ffe80`). Before, `rsp` held `0x5ffe40`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe80`. `rip` was `0x7ff7010b148e` and is now `0x7ff7010b1491`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 34 of 35, line 65: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7010b1491 <main.main_Pop_Registers+5>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7010b1492     <main.main_Pop_Regi…
  rbx 0x7ff7010b7040     140698851176512        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
* rbp 0x7ff7010b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7010b10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7010b14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff7010b7048`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbp` was `0x5ffe80` and is now `0x7ff7010b7048`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7010b1491` and is now `0x7ff7010b1492`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `48 70 0b 01 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 35, line 66: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7010b1492 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7010b10c9     <__tmainCRTStartup+…
  rbx 0x7ff7010b7040     140698851176512        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x67def0           6807280                es     0x2b               43
  rbp 0x7ff7010b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x67de70           6807152                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7010b14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff7010b3000
0x7ff7010b3000 <__data_start__>:    0x64    0x6f    0x6f    0x72    0x20    0x62    0x65    0x66
0x7ff7010b3008 <__data_start__+8>:    0x6f    0x72    0x65    0x20    0x25    0x64    0x2c    0x20
0x7ff7010b3010 <__data_start__+16>:    0x64    0x6f    0x6f    0x72    0x20    0x61    0x66    0x74
0x7ff7010b3018 <__data_start__+24>:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7010b10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7010b1492` and is now `0x7ff7010b10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 0b 01 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 20 to 53 of the 53 steps of `chain`.** You find all of them in the extra book [26-frames.pdf](../textbook/steps/26-frames.pdf).

---

## More Programs

The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `fixed` (8), `gaps` (10), `order` (8), `route` (22), `swap` (16), `trace` (8).

[Back to Week 37](WEEK037.md)
