# Week 14a: Every Line and Every Step in GDB

This is the second notebook of [Week 14](WEEK014.md), *Windows, Memory and Your Program: The Stack, the Heap and Threads*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 13a](../WEEK013/WEEK013a.md) has stopped. There you also find the source code of `where`, and the way into `gdb`.

#### Step 11 of 24, line 76: `call GetProcessHeap`

*ask Windows for the heap*

```text
(gdb) x/i $rip
=> 0x7ff785f2148d <main.main_Heap>:    call   0x7ff785f228c0 <GetProcessHeap>
(gdb) nexti
(gdb) info registers
* rax 0x7d0000           8192000                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21492     <main.main_Heap+5>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `GetProcessHeap`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8192000 (in hex `0x7d0000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x18` and is now `0x7d0000`. `rip` was `0x7ff785f2148d` and is now `0x7ff785f21492`. The instruction is 5 bytes long (`e8 2e 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 24, line 77: `mov rcx, rax`

*load the heap*

```text
(gdb) x/i $rip
=> 0x7ff785f21492 <main.main_Heap+5>:    mov    rcx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7d0000           8192000                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21495     <main.main_Heap+8>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7d0000           8192000                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rcx`. The number is 8192000 (in hex `0x7d0000`). Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7d0000`. `rip` was `0x7ff785f21492` and is now `0x7ff785f21495`. The instruction is 3 bytes long (`48 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 24, line 78: `xor edx, edx`

*load no special wishes*

```text
(gdb) x/i $rip
=> 0x7ff785f21495 <main.main_Heap+8>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7d0000           8192000                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f21497     <main.main_Heap+10>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0000           8192000                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff785f21495` and is now `0x7ff785f21497`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 79: `mov r8d, HEAP_BYTES`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x7ff785f21497 <main.main_Heap+10>:    mov    r8d,0x40
(gdb) stepi
(gdb) info registers
  rax 0x7d0000           8192000              * r8  0x40               64                   * rip    0x7ff785f2149d     <main.main_Heap+16>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0000           8192000                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It puts the number 64 (in hex `0x40`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x40`. `rip` was `0x7ff785f21497` and is now `0x7ff785f2149d`. The instruction is 6 bytes long (`41 b8 40 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 24, line 80: `call HeapAlloc`

*get them*

```text
(gdb) x/i $rip
=> 0x7ff785f2149d <main.main_Heap+16>:    call   0x7ff785f228b8 <HeapAlloc>
(gdb) nexti
(gdb) info registers
* rax 0x7e4850           8276048              * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214a2     <main.main_Heap+21>
  rbx 0x7ff785f27050     140701080907856      * r9  0x7d0070           8192112              * eflags 0x202              [ IF ]
  rcx 0x7d0000           8192000              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `HeapAlloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8276048 (in hex `0x7e4850`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7d0000` and is now `0x7e4850`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x40` and is now `0x7ffffffffffffffc`. `r9` was `0x2042` and is now `0x7d0070`. `r10` was `0x5ffa70` and is now `0x1`. `r11` was `0x5ffcb0` and is now `0x1`. `rip` was `0x7ff785f2149d` and is now `0x7ff785f214a2`. The instruction is 5 bytes long (`e8 16 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 24, line 81: `lea rcx, [Text_Heap]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff785f214a2 <main.main_Heap+21>:    lea    rcx,[rip+0x1b78]        # 0x7ff785f23021 <Text_Heap>
(gdb) stepi
(gdb) info registers
  rax 0x7e4850           8276048                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214a9     <main.main_Heap+28>
  rbx 0x7ff785f27050     140701080907856        r9  0x7d0070           8192112                eflags 0x202              [ IF ]
* rcx 0x7ff785f23021     140701080891425        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f23021` goes into `rcx`. This is the address of `Text_Heap`.
- **Registers:**  `rcx` was `0x7d0000` and is now `0x7ff785f23021`. `rip` was `0x7ff785f214a2` and is now `0x7ff785f214a9`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 82: `mov rdx, rax`

*load address of the new bytes*

```text
(gdb) x/i $rip
=> 0x7ff785f214a9 <main.main_Heap+28>:    mov    rdx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7e4850           8276048                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214ac     <main.main_Heap+31>
  rbx 0x7ff785f27050     140701080907856        r9  0x7d0070           8192112                eflags 0x202              [ IF ]
  rcx 0x7ff785f23021     140701080891425        r10 0x1                1                      cs     0x33               51
* rdx 0x7e4850           8276048                r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff785f27030
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rdx`. The number is 8276048 (in hex `0x7e4850`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7e4850`. `rip` was `0x7ff785f214a9` and is now `0x7ff785f214ac`. The instruction is 3 bytes long (`48 89 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 24, line 83: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff785f214ac <main.main_Heap+31>:    call   0x7ff785f22620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214b1     <main.main_Stack>
  rbx 0x7ff785f27050     140701080907856      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007e4850
0x5ffe70:    0x7ffffffffffffffc    0x00000000007d0070
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7e4850` and is now `0x18`. `rcx` was `0x7ff785f23021` and is now `0x5ffdb0`. `rdx` was `0x7e4850` and is now `0x10000`. `r9` was `0x7d0070` and is now `0x2042`. `r10` was `0x1` and is now `0x5ffa70`. `r11` was `0x1` and is now `0x5ffcb0`. `rip` was `0x7ff785f214ac` and is now `0x7ff785f214b1`. The instruction is 5 bytes long (`e8 6f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 24, line 85: `lea rcx, [Text_Stack]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff785f214b1 <main.main_Stack>:    lea    rcx,[rip+0x1b74]        # 0x7ff785f2302c <Text_Stack>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214b8     <main.main_Stack+7>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff785f2302c     140701080891436        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007e4850
0x5ffe70:    0x7ffffffffffffffc    0x00000000007d0070
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff785f2302c` goes into `rcx`. This is the address of `Text_Stack`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff785f2302c`. `rip` was `0x7ff785f214b1` and is now `0x7ff785f214b8`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 24, line 86: `mov rdx, rsp`

*load address of the stack top*

```text
(gdb) x/i $rip
=> 0x7ff785f214b8 <main.main_Stack+7>:    mov    rdx,rsp
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214bb     <main.main_Stack+10>
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff785f2302c     140701080891436        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x5ffe60           6291040                r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007e4850
0x5ffe70:    0x7ffffffffffffffc    0x00000000007d0070
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdx`. The number is 6291040 (in hex `0x5ffe60`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x5ffe60`. `rip` was `0x7ff785f214b8` and is now `0x7ff785f214bb`. The instruction is 3 bytes long (`48 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 24, line 87: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff785f214bb <main.main_Stack+10>:    call   0x7ff785f22620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214c0     <main.main_Pop_Regi…
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe60
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff785f2302c` and is now `0x5ffdb0`. `rdx` was `0x5ffe60` and is now `0x10000`. `rip` was `0x7ff785f214bb` and is now `0x7ff785f214c0`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 24, line 89: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff785f214c0 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214c2     <main.main_Pop_Regi…
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe60
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff785f210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff785f214c0` and is now `0x7ff785f214c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 24, line 90: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff785f214c2 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f214c6     <main.main_Pop_Regi…
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff785f210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff785f214d0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff785f214c2` and is now `0x7ff785f214c6`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 24 of 24, line 91: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff785f214c6 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff785f210c9     <__tmainCRTStartup+…
  rbx 0x7ff785f27050     140701080907856        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff785f27058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff785f214d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/55xb 0x7ff785f23000
0x7ff785f23000 <__data_start__>:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x7ff785f23008 <__data_start__+8>:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x7ff785f23010 <Text_Data+5>:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x7ff785f23018 <Text_Room+2>:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x7ff785f23020 <Text_Room+10>:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x7ff785f23028 <Text_Heap+7>:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x7ff785f23030 <Text_Stack+4>:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff785f210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff785f214c6` and is now `0x7ff785f210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 f2 85 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 11 to 24 of the 24 steps of `where`.** You find all of them in the extra book [11-system.pdf](../textbook/steps/11-system.pdf).

---

[Back to Week 14](WEEK014.md)
