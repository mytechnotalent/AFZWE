# Week 46a: Every Line and Every Step in GDB

This is the second notebook of [Week 46](WEEK046.md), *Project: A Text Adventure, the Engine and the Loop of Every Game*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 45a](../WEEK045/WEEK045a.md) has stopped. There you also find the source code of `adventure`, and the way into `gdb`.

#### Step 61 of 754, line 271: `cmp eax, 'n'`

*north?*

```text
(gdb) x/i $rip
=> 0x7ff639aa158a <Obey.Obey_Push_Registers+21>:    cmp    eax,0x6e
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa158d     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 110 (in hex `0x6e`). Secretly it subtracts: 110 − 110 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa158a` and is now `0x7ff639aa158d`. The instruction is 3 bytes long (`83 f8 6e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 754, line 272: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa158d <Obey.Obey_Push_Registers+24>:    je     0x7ff639aa15c9 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15c9     <Obey.Obey_Walk>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Obey_Walk`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa158d` and is now `0x7ff639aa15c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 754, line 292: `call Walk`

*go there*

```text
(gdb) x/i $rip
=> 0x7ff639aa15c9 <Obey.Obey_Walk>:    call   0x7ff639aa1526 <Walk.Walk_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1526     <Walk.Walk_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
0x5ffe38:    0x00007ff639aa3000    0x0000000000000000
0x5ffe48:    0x0000000000000042    0x0000000000000001
0x5ffe58:    0x00007ff639aa15fe    0x00007ffd15fe8c40
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa15ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Walk`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff639aa15c9` and is now `0x7ff639aa1526`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `ce 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa15ce`.

#### Step 64 of 754, line 228: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1526 <Walk.Walk_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1527     <Walk.Walk_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe28` becomes `0x5ffe20`. Then the number `0x7ff639aa7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe20`. `rip` was `0x7ff639aa1526` and is now `0x7ff639aa1527`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe20`, holds `40 70 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa7040`.

#### Step 65 of 754, line 229: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1527 <Walk.Walk_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa152b     <Walk.Walk_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 − 32 = 6290944 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe00`. `rip` was `0x7ff639aa1527` and is now `0x7ff639aa152b`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 66 of 754, line 230: `mov ebx, ecx`

*keep the way*

```text
(gdb) x/i $rip
=> 0x7ff639aa152b <Walk.Walk_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa152d     <Walk.Walk_Push_Reg…
* rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `0`. Before, `ebx` held `0x39aa7040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff639aa7040` and is now `0x0`. `rip` was `0x7ff639aa152b` and is now `0x7ff639aa152d`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 754, line 231: `mov ecx, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x7ff639aa152d <Walk.Walk_Push_Registers+7>:    mov    ecx,DWORD PTR [rip+0x1c91]        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1533     <Walk.Walk_Push_Reg…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Place]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff639aa152d` and is now `0x7ff639aa1533`. The instruction is 6 bytes long (`8b 0d 91 1c 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 68 of 754, line 232: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x7ff639aa1533 <Walk.Walk_Push_Registers+13>:    call   0x7ff639aa1450 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1450     <Find_Room.Find_Roo…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1538    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa1538`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff639aa1533` and is now `0x7ff639aa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `38 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa1538`.

#### Step 69 of 754, line 117: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff639aa1450 <Find_Room.Find_Room_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1452     <Find_Room.Find_Roo…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1538    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. Before, `eax` held 110 (in hex `0x6e`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x6e` and is now `0x0`. `rip` was `0x7ff639aa1450` and is now `0x7ff639aa1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 754, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1452 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1455     <Find_Room.Find_Roo…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1538    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** It multiplies with a sign: 0 × 32 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff639aa1452` and is now `0x7ff639aa1455`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 754, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x7ff639aa1455 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x1ca8]        # 0x7ff639aa3104 <Rooms>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145c     <Find_Room.Find_Roo…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
* rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1538    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa3104` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff639aa3104`. `rip` was `0x7ff639aa1455` and is now `0x7ff639aa145c`. The instruction is 7 bytes long (`48 8d 0d a8 1c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 754, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x7ff639aa145c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145f     <Find_Room.Find_Roo…
  rbx 0x0                0                      r9  0x72f000           7532544              * eflags 0x202              [ IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1538    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** `rax` held `0`. `rcx` holds `0x7ff639aa3104`. The processor calculates 0 + 0x7ff639aa3104 = 0x7ff639aa3104 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0x7ff639aa3104`. `rip` was `0x7ff639aa145c` and is now `0x7ff639aa145f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 754, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa145f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1538     <Walk.Walk_Push_Reg…
  rbx 0x0                0                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa1538`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `rip` was `0x7ff639aa145f` and is now `0x7ff639aa1538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `38 15 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 74 of 754, line 233: `mov ebx, [rax+WAYS+rbx*4]`

*where does this way go?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1538 <Walk.Walk_Push_Registers+18>:    mov    ebx,DWORD PTR [rax+rbx*4+0x10]
(gdb) x/4xb 0x7ff639aa3114
0x7ff639aa3114 <Rooms+16>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa153c     <Walk.Walk_Check>
* rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
(gdb) x/4xb 0x7ff639aa3114
0x7ff639aa3114 <Rooms+16>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff639aa3104` and `rbx` holds `0`. It calculates `rax+rbx*4+0x10` and gets `0x7ff639aa3114`. That is the place that we call `Rooms+16`. It copies 4 bytes from the memory at `[rax+WAYS+rbx*4]` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. The memory at `[rax+WAYS+rbx*4]` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff639aa1538` and is now `0x7ff639aa153c`. The instruction is 4 bytes long (`8b 5c 98 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa3114` (`Rooms+16`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 75 of 754, line 235: `lea rcx, [Say_Wall]`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x7ff639aa153c <Walk.Walk_Check>:    lea    rcx,[rip+0x1cfb]        # 0x7ff639aa323e <Say_Wall>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1543     <Walk.Walk_Check+7>
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
* rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa323e` goes into `rcx`. This is the address of `Say_Wall`.
- **Registers:**  `rcx` was `0x7ff639aa3104` and is now `0x7ff639aa323e`. `rip` was `0x7ff639aa153c` and is now `0x7ff639aa1543`. The instruction is 7 bytes long (`48 8d 0d fb 1c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 754, line 236: `cmp ebx, NO_WAY`

*is there no way?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1543 <Walk.Walk_Check+7>:    cmp    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1546     <Walk.Walk_Check+10>
  rbx 0x1                1                      r9  0x72f000           7532544              * eflags 0x213              [ CF AF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `0xffffffff`. Secretly it subtracts: 1 − -1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa1543` and is now `0x7ff639aa1546`. The instruction is 3 bytes long (`83 fb ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 754, line 237: `je .Walk_Say`

*right, say it*

```text
(gdb) x/i $rip
=> 0x7ff639aa1546 <Walk.Walk_Check+10>:    je     0x7ff639aa156a <Walk.Walk_Say>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1548     <Walk.Walk_Check+12>
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x213              [ CF AF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1546` and is now `0x7ff639aa1548`. The instruction is 2 bytes long (`74 22`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 754, line 238: `cmp ebx, GOAL`

*is it the locked room?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1548 <Walk.Walk_Check+12>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa154b     <Walk.Walk_Check+15>
  rbx 0x1                1                      r9  0x72f000           7532544              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa1548` and is now `0x7ff639aa154b`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 754, line 239: `jne .Walk_Go`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa154b <Walk.Walk_Check+15>:    jne    0x7ff639aa155d <Walk.Walk_Go>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa155d     <Walk.Walk_Go>
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Walk_Go`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa154b` and is now `0x7ff639aa155d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 754, line 244: `mov [Place], ebx`

*the player is in the new room*

```text
(gdb) x/i $rip
=> 0x7ff639aa155d <Walk.Walk_Go>:    mov    DWORD PTR [rip+0x1c61],ebx        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1563     <Walk.Walk_Go+6>
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from `ebx` into the memory at `[Place]`. The number is `1`. Before, the memory at `[Place]` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff639aa155d` and is now `0x7ff639aa1563`. The instruction is 6 bytes long (`89 1d 61 1c 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff639aa31c4` (`Place`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 81 of 754, line 245: `call Show_Room`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff639aa1563 <Walk.Walk_Go+6>:    call   0x7ff639aa14a4 <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a4     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa1568`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff639aa1563` and is now `0x7ff639aa14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `68 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa1568`.

#### Step 82 of 754, line 171: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a4 <Show_Room.Show_Room_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a8     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544              * eflags 0x202              [ IF ]
  rcx 0x7ff639aa323e     140695506137662        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** `rsp` held 6290936 (in hex `0x5ffdf8`). The processor calculates 6290936 − 40 = 6290896 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdd0`. `rip` was `0x7ff639aa14a4` and is now `0x7ff639aa14a8`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 83 of 754, line 172: `mov ecx, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a8 <Show_Room.Show_Room_Push_Registers+4>:    mov    ecx,DWORD PTR [rip+0x1d16]        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14ae     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `ecx`. The number is `1`. Before, `ecx` held `0x39aa323e`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff639aa323e` and is now `0x1`. `rip` was `0x7ff639aa14a8` and is now `0x7ff639aa14ae`. The instruction is 6 bytes long (`8b 0d 16 1d 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 84 of 754, line 173: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x7ff639aa14ae <Show_Room.Show_Room_Push_Registers+10>:    call   0x7ff639aa1450 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1450     <Find_Room.Find_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14b3    0x0000000000000001
0x5ffdd8:    0x00007ffd15eb82f0    0x000000000072df40
0x5ffde8:    0x000000000000006e    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa14b3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff639aa14ae` and is now `0x7ff639aa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `b3 14 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa14b3`.

#### Step 85 of 754, line 117: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff639aa1450 <Find_Room.Find_Room_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1452     <Find_Room.Find_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14b3    0x0000000000000001
0x5ffdd8:    0x00007ffd15eb82f0    0x000000000072df40
0x5ffde8:    0x000000000000006e    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `1`. Before, `eax` held `0x39aa3104`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff639aa3104` and is now `0x1`. `rip` was `0x7ff639aa1450` and is now `0x7ff639aa1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 754, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1452 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
* rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1455     <Find_Room.Find_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14b3    0x0000000000000001
0x5ffdd8:    0x00007ffd15eb82f0    0x000000000072df40
0x5ffde8:    0x000000000000006e    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** It multiplies with a sign: 1 × 32 = 32. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x20`. `rip` was `0x7ff639aa1452` and is now `0x7ff639aa1455`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 754, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x7ff639aa1455 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x1ca8]        # 0x7ff639aa3104 <Rooms>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145c     <Find_Room.Find_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x202              [ IF ]
* rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14b3    0x0000000000000001
0x5ffdd8:    0x00007ffd15eb82f0    0x000000000072df40
0x5ffde8:    0x000000000000006e    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa3104` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff639aa3104`. `rip` was `0x7ff639aa1455` and is now `0x7ff639aa145c`. The instruction is 7 bytes long (`48 8d 0d a8 1c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 754, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x7ff639aa145c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x7ff639aa3124     140695506137380        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145f     <Find_Room.Find_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544              * eflags 0x206              [ PF IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14b3    0x0000000000000001
0x5ffdd8:    0x00007ffd15eb82f0    0x000000000072df40
0x5ffde8:    0x000000000000006e    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** `rax` held 32 (in hex `0x20`). `rcx` holds `0x7ff639aa3104`. The processor calculates 32 + 0x7ff639aa3104 = 0x7ff639aa3124 and puts the result into `rax`.
- **Registers:**  `rax` was `0x20` and is now `0x7ff639aa3124`. `rip` was `0x7ff639aa145c` and is now `0x7ff639aa145f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 754, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa145f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3124     140695506137380        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14b3     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa14b3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff639aa145f` and is now `0x7ff639aa14b3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `b3 14 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 90 of 754, line 174: `lea rcx, [Form_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa14b3 <Show_Room.Show_Room_Push_Registers+15>:    lea    rcx,[rip+0x1d0e]        # 0x7ff639aa31c8 <Form_Room>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3124     140695506137380        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14ba     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
* rcx 0x7ff639aa31c8     140695506137544        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31c8` goes into `rcx`. This is the address of `Form_Room`.
- **Registers:**  `rcx` was `0x7ff639aa3104` and is now `0x7ff639aa31c8`. `rip` was `0x7ff639aa14b3` and is now `0x7ff639aa14ba`. The instruction is 7 bytes long (`48 8d 0d 0e 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 754, line 175: `mov rdx, [rax+NAME]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff639aa14ba <Show_Room.Show_Room_Push_Registers+22>:    mov    rdx,QWORD PTR [rax]
(gdb) x/8xb 0x7ff639aa3124
0x7ff639aa3124 <Rooms+32>:    0x29    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3124     140695506137380        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14bd     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x7ff639aa31c8     140695506137544        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff639aa3029     140695506137129        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
(gdb) x/8xb 0x7ff639aa3124
0x7ff639aa3124 <Rooms+32>:    0x29    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff639aa3124`. That is the address: `0x7ff639aa3124`. That is the place that we call `Rooms+32`. It copies 8 bytes from the memory at `[rax+NAME]` into `rdx`. The number is `0x7ff639aa3029`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rax+NAME]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff639aa3029`. `rip` was `0x7ff639aa14ba` and is now `0x7ff639aa14bd`. The instruction is 3 bytes long (`48 8b 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa3124` (`Rooms+32`): `29 30 aa 39 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff639aa3029`.

#### Step 92 of 754, line 176: `mov r8, [rax+TEXT]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff639aa14bd <Show_Room.Show_Room_Push_Registers+25>:    mov    r8,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x7ff639aa312c
0x7ff639aa312c <Rooms+40>:    0x32    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3124     140695506137380      * r8  0x7ff639aa3032     140695506137138      * rip    0x7ff639aa14c1     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x7ff639aa31c8     140695506137544        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff639aa3029     140695506137129        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ffd15eb82f0
0x5ffde0:    0x000000000072df40    0x000000000000006e
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
(gdb) x/8xb 0x7ff639aa312c
0x7ff639aa312c <Rooms+40>:    0x32    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff639aa3124`. It calculates `rax+0x8` and gets `0x7ff639aa312c`. That is the place that we call `Rooms+40`. It copies 8 bytes from the memory at `[rax+TEXT]` into `r8`. The number is `0x7ff639aa3032`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. The memory at `[rax+TEXT]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff639aa3032`. `rip` was `0x7ff639aa14bd` and is now `0x7ff639aa14c1`. The instruction is 4 bytes long (`4c 8b 40 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa312c` (`Rooms+40`): `32 30 aa 39 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff639aa3032`.

#### Step 93 of 754, line 177: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff639aa14c1 <Show_Room.Show_Room_Push_Registers+29>:    call   0x7ff639aa2760 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x44               68                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14c6     <Show_Room.Show_Roo…
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd20           6290720              * r10 0x7ff639aa3032     140695506137138        cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 68 (in hex `0x44`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff639aa3124` and is now `0x44`. `rcx` was `0x7ff639aa31c8` and is now `0x5ffd20`. `rdx` was `0x7ff639aa3029` and is now `0x10000`. `r8` was `0x7ff639aa3032` and is now `0x7ffffffffffffffc`. `r9` was `0x72f000` and is now `0x2042`. `r10` was `0x0` and is now `0x7ff639aa3032`. `r11` was `0x246` and is now `0x5ffc20`. `rip` was `0x7ff639aa14c1` and is now `0x7ff639aa14c6`. The instruction is 5 bytes long (`e8 9a 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 754, line 178: `mov ecx, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x7ff639aa14c6 <Show_Room.Show_Room_Push_Registers+34>:    mov    ecx,DWORD PTR [rip+0x1cf8]        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14cc     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `ecx`. The number is `1`. Before, `ecx` held `0x5ffd20`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd20` and is now `0x1`. `rip` was `0x7ff639aa14c6` and is now `0x7ff639aa14cc`. The instruction is 6 bytes long (`8b 0d f8 1c 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 95 of 754, line 179: `lea rdx, [Form_See]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa14cc <Show_Room.Show_Room_Push_Registers+40>:    lea    rdx,[rip+0x1d03]        # 0x7ff639aa31d6 <Form_See>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14d3     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
* rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31d6` goes into `rdx`. This is the address of `Form_See`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff639aa31d6`. `rip` was `0x7ff639aa14cc` and is now `0x7ff639aa14d3`. The instruction is 7 bytes long (`48 8d 15 03 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 754, line 180: `call Show_Things`

*show what lies here*

```text
(gdb) x/i $rip
=> 0x7ff639aa14d3 <Show_Room.Show_Room_Push_Registers+47>:    call   0x7ff639aa1460 <Show_Things.Show_Things_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1460     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
0x5ffde8:    0x000000000072f000    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa14d8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Things`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff639aa14d3` and is now `0x7ff639aa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `d8 14 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa14d8`.

#### Step 97 of 754, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1460 <Show_Things.Show_Things_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1461     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000001    0x00007ff639aa14d8
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdc8` becomes `0x5ffdc0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdc0`. `rip` was `0x7ff639aa1460` and is now `0x7ff639aa1461`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 98 of 754, line 135: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1461 <Show_Things.Show_Things_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1463     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x0000000000000001    0x0000000000000001
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
0x5ffde8:    0x000000000072f000    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdc0` becomes `0x5ffdb8`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff639aa1461` and is now `0x7ff639aa1463`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 99 of 754, line 136: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1463 <Show_Things.Show_Things_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1465     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb0           0x5ffdb0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
0x5ffdc0:    0x0000000000000001    0x00007ff639aa14d8
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdb8` becomes `0x5ffdb0`. Then the number 7528400 (in hex `0x72dfd0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdb0`. `rip` was `0x7ff639aa1463` and is now `0x7ff639aa1465`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb0`, holds `d0 df 72 00 00 00 00 00`. As a number that is 7528400 (in hex `0x72dfd0`).

#### Step 100 of 754, line 137: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1465 <Show_Things.Show_Things_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1467     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffda8           0x5ffda8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda8:    0x0000000000000000    0x000000000072dfd0
0x5ffdb8:    0x0000000000000001    0x0000000000000001
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdb0` becomes `0x5ffda8`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdb0` and is now `0x5ffda8`. `rip` was `0x7ff639aa1465` and is now `0x7ff639aa1467`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffda8`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 101 of 754, line 138: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1467 <Show_Things.Show_Things_Push_Registers+7>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa146b     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rsp` held 6290856 (in hex `0x5ffda8`). The processor calculates 6290856 − 40 = 6290816 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffda8` and is now `0x5ffd80`. `rip` was `0x7ff639aa1467` and is now `0x7ff639aa146b`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 102 of 754, line 139: `mov r12d, ecx`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff639aa146b <Show_Things.Show_Things_Push_Registers+11>:    mov    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa146e     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It copies 4 bytes from `ecx` into `r12d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff639aa146b` and is now `0x7ff639aa146e`. The instruction is 3 bytes long (`41 89 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 754, line 140: `mov r13, rdx`

*keep the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa146e <Show_Things.Show_Things_Push_Registers+14>:    mov    r13,rdx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1471     <Show_Things.Show_T…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It copies 8 bytes from `rdx` into `r13`. The number is `0x7ff639aa31d6`. Before, `r13` held `0x72dfd0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r13` was `0x72dfd0` and is now `0x7ff639aa31d6`. `rip` was `0x7ff639aa146e` and is now `0x7ff639aa1471`. The instruction is 3 bytes long (`49 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 754, line 141: `lea rbx, [Items]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa1471 <Show_Things.Show_Things_Push_Registers+17>:    lea    rbx,[rip+0x1d2c]        # 0x7ff639aa31a4 <Items>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1478     <Show_Things.Show_T…
* rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31a4` goes into `rbx`. This is the address of `Items`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff639aa31a4`. `rip` was `0x7ff639aa1471` and is now `0x7ff639aa1478`. The instruction is 7 bytes long (`48 8d 1d 2c 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 754, line 142: `mov r14d, ITEMS`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1478 <Show_Things.Show_Things_Push_Registers+24>:    mov    r14d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa147e     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x2                2                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It puts the number `2` into `r14d`. That fills 4 bytes. Before, `r14d` held `0`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x2`. `rip` was `0x7ff639aa1478` and is now `0x7ff639aa147e`. The instruction is 6 bytes long (`41 be 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 754, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x7ff639aa147e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x7ff639aa31ac
0x7ff639aa31ac <Items+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1482     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
(gdb) x/4xb 0x7ff639aa31ac
0x7ff639aa31ac <Items+8>:    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff639aa31a4`. It calculates `rbx+0x8` and gets `0x7ff639aa31ac`. That is the place that we call `Items+8`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `2`, with `r12d`, which holds `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa147e` and is now `0x7ff639aa1482`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31ac` (`Items+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 107 of 754, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa1482 <Show_Things.Show_Things_Next+4>:    jne    0x7ff639aa148f <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa148f     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa1482` and is now `0x7ff639aa148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 754, line 150: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa148f <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1493     <Show_Things.Show_T…
* rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rbx` held `0x7ff639aa31a4`. The processor calculates 0x7ff639aa31a4 + 16 = 0x7ff639aa31b4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff639aa31a4` and is now `0x7ff639aa31b4`. `rip` was `0x7ff639aa148f` and is now `0x7ff639aa1493`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 754, line 151: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x7ff639aa1493 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1496     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `r14d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r14` was `0x2` and is now `0x1`. `rip` was `0x7ff639aa1493` and is now `0x7ff639aa1496`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 754, line 152: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1496 <Show_Things.Show_Things_Skip+7>:    jne    0x7ff639aa147e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa147e     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff639aa1496` and is now `0x7ff639aa147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 754, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x7ff639aa147e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x7ff639aa31bc
0x7ff639aa31bc <Items+24>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1482     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
(gdb) x/4xb 0x7ff639aa31bc
0x7ff639aa31bc <Items+24>:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff639aa31b4`. It calculates `rbx+0x8` and gets `0x7ff639aa31bc`. That is the place that we call `Items+24`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `3`, with `r12d`, which holds `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa147e` and is now `0x7ff639aa1482`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31bc` (`Items+24`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 112 of 754, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa1482 <Show_Things.Show_Things_Next+4>:    jne    0x7ff639aa148f <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa148f     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa1482` and is now `0x7ff639aa148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 754, line 150: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa148f <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1493     <Show_Things.Show_T…
* rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rbx` held `0x7ff639aa31b4`. The processor calculates 0x7ff639aa31b4 + 16 = 0x7ff639aa31c4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff639aa31b4` and is now `0x7ff639aa31c4`. `rip` was `0x7ff639aa148f` and is now `0x7ff639aa1493`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 754, line 151: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x7ff639aa1493 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1496     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `r14d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x7ff639aa1493` and is now `0x7ff639aa1496`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 754, line 152: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1496 <Show_Things.Show_Things_Skip+7>:    jne    0x7ff639aa147e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1498     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd80           0x5ffd80               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd80:    0x0000000000000010    0x0000000000001000
0x5ffd90:    0x00000000005ffdd8    0x00007ffd15eb7c49
0x5ffda0:    0x0000000000000000    0x0000000000000000
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1496` and is now `0x7ff639aa1498`. The instruction is 2 bytes long (`75 e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 754, line 154: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1498 <Show_Things.Show_Things_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa149c     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffda8           0x5ffda8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda8:    0x0000000000000000    0x000000000072dfd0
0x5ffdb8:    0x0000000000000001    0x0000000000000001
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
```

- **What:** `rsp` held 6290816 (in hex `0x5ffd80`). The processor calculates 6290816 + 40 = 6290856 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffd80` and is now `0x5ffda8`. `rip` was `0x7ff639aa1498` and is now `0x7ff639aa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 117 of 754, line 155: `pop r14`

*pop r14 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa149c <Show_Things.Show_Things_Pop_Registers+4>:    pop    r14
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa149e     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb0           0x5ffdb0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb0:    0x000000000072dfd0    0x0000000000000001
0x5ffdc0:    0x0000000000000001    0x00007ff639aa14d8
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r14`: `0`. Then `rsp` becomes 8 larger: `0x5ffda8` becomes `0x5ffdb0`.
- **Registers:**  `rsp` was `0x5ffda8` and is now `0x5ffdb0`. `rip` was `0x7ff639aa149c` and is now `0x7ff639aa149e`. The instruction is 2 bytes long (`41 5e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffda8`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 118 of 754, line 156: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa149e <Show_Things.Show_Things_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a0     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x0000000000000001    0x0000000000000001
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
0x5ffde8:    0x000000000072f000    0x0000000000000001
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7528400 (in hex `0x72dfd0`). Then `rsp` becomes 8 larger: `0x5ffdb0` becomes `0x5ffdb8`.
- **Registers:**  `rsp` was `0x5ffdb0` and is now `0x5ffdb8`. `r13` was `0x7ff639aa31d6` and is now `0x72dfd0`. `rip` was `0x7ff639aa149e` and is now `0x7ff639aa14a0`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb0`. There stood `d0 df 72 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 119 of 754, line 157: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a0 <Show_Things.Show_Things_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a2     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x0000000000000001    0x00007ff639aa14d8
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffdb8` becomes `0x5ffdc0`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff639aa14a0` and is now `0x7ff639aa14a2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 120 of 754, line 158: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a2 <Show_Things.Show_Things_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a3     <Show_Things.Show_T…
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff639aa14d8    0x0000000000000001
0x5ffdd8:    0x00007ff639aa3029    0x00007ff639aa3032
0x5ffde8:    0x000000000072f000    0x0000000000000001
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x5ffdc0` becomes `0x5ffdc8`.
- **Registers:**  `rbx` was `0x7ff639aa31c4` and is now `0x1`. `rsp` was `0x5ffdc0` and is now `0x5ffdc8`. `rip` was `0x7ff639aa14a2` and is now `0x7ff639aa14a3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 121 of 754, line 159: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a3 <Show_Things.Show_Things_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14d8     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000001    0x00007ff639aa3029
0x5ffde0:    0x00007ff639aa3032    0x000000000072f000
0x5ffdf0:    0x0000000000000001    0x00007ff639aa1568
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa14d8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff639aa14a3` and is now `0x7ff639aa14d8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `d8 14 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 754, line 182: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14d8 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14dc     <Show_Room.Show_Roo…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff639aa1568    0x00007ff639aa7048
0x5ffe08:    0x00007ffd15eb8182    0x0000000000000001
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
```

- **What:** `rsp` held 6290896 (in hex `0x5ffdd0`). The processor calculates 6290896 + 40 = 6290936 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdf8`. `rip` was `0x7ff639aa14d8` and is now `0x7ff639aa14dc`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 123 of 754, line 183: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa14dc <Show_Room.Show_Room_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1568     <Walk.Walk_Go+11>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa1568`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `rip` was `0x7ff639aa14dc` and is now `0x7ff639aa1568`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `68 15 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 124 of 754, line 246: `jmp .Walk_Pop_Registers`

*done*

```text
(gdb) x/i $rip
=> 0x7ff639aa1568 <Walk.Walk_Go+11>:    jmp    0x7ff639aa156f <Walk.Walk_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa156f     <Walk.Walk_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x00007ff639aa7048    0x00007ffd15eb8182
0x5ffe10:    0x0000000000000001    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
```

- **What:** This jump asks nothing. It always goes to `.Walk_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff639aa1568` and is now `0x7ff639aa156f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 754, line 250: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa156f <Walk.Walk_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1573     <Walk.Walk_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa15ce
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 32 = 6290976 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe20`. `rip` was `0x7ff639aa156f` and is now `0x7ff639aa1573`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 126 of 754, line 251: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1573 <Walk.Walk_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1574     <Walk.Walk_Pop_Regi…
* rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa15ce    0x00000000005ffe10
0x5ffe38:    0x00007ff639aa3000    0x0000000000000000
0x5ffe48:    0x0000000000000042    0x0000000000000001
0x5ffe58:    0x00007ff639aa15fe    0x00007ffd15fe8c40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff639aa7040`. Then `rsp` becomes 8 larger: `0x5ffe20` becomes `0x5ffe28`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff639aa7040`. `rsp` was `0x5ffe20` and is now `0x5ffe28`. `rip` was `0x7ff639aa1573` and is now `0x7ff639aa1574`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe20`. There stood `40 70 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 127 of 754, line 252: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa1574 <Walk.Walk_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15ce     <Obey.Obey_Pop_Regi…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa15ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff639aa1574` and is now `0x7ff639aa15ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `ce 15 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 128 of 754, line 294: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa15ce <Obey.Obey_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15d2     <Obey.Obey_Pop_Regi…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff639aa15fe    0x00007ffd15fe8c40
0x5ffe68:    0x00007ffd15fe8c40    0x00007ff639aa7040
0x5ffe78:    0x00007ffd15fe8c98    0x0000000000000001
0x5ffe88:    0x00007ff639aa10c9    0x00007ff600000002
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff639aa15ce` and is now `0x7ff639aa15d2`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 129 of 754, line 295: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa15d2 <Obey.Obey_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15fe     <main.main_Next+22>
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa15fe`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff639aa15d2` and is now `0x7ff639aa15fe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `fe 15 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 130 of 754, line 319: `cmp dword [Place], GOAL`

*is the player in the last room?*

```text
(gdb) x/i $rip
=> 0x7ff639aa15fe <main.main_Next+22>:    cmp    DWORD PTR [rip+0x1bbf],0x4        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1605     <main.main_Next+29>
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. `cmp` compares the memory at `[Place]`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa15fe` and is now `0x7ff639aa1605`. The instruction is 7 bytes long (`83 3d bf 1b 00 00 04`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 131 of 754, line 320: `jne .main_Next`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa1605 <main.main_Next+29>:    jne    0x7ff639aa15e8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x44               68                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15e8     <main.main_Next>
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x7ff639aa3032     140695506137138        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff639aa1605` and is now `0x7ff639aa15e8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 754, line 312: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa15e8 <main.main_Next>:    call   0x7ff639aa28f0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15ed     <main.main_Next+5>
  rbx 0x7ff639aa7040     140695506153536      * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x44` and is now `0xa`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x7ff639aa31d6` and is now `0x10000`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x7ff639aa3032` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff639aa15e8` and is now `0x7ff639aa15ed`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 754, line 313: `cmp eax, 'q'`

*quit?*

```text
(gdb) x/i $rip
=> 0x7ff639aa15ed <main.main_Next+5>:    cmp    eax,0x71
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f0     <main.main_Next+8>
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x287              [ CF PF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 113 (in hex `0x71`). Secretly it subtracts: 10 − 113 = -103. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa15ed` and is now `0x7ff639aa15f0`. The instruction is 3 bytes long (`83 f8 71`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 754, line 314: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f0 <main.main_Next+8>:    je     0x7ff639aa1613 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f2     <main.main_Next+10>
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa15f0` and is now `0x7ff639aa15f2`. The instruction is 2 bytes long (`74 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 754, line 315: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f2 <main.main_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f5     <main.main_Next+13>
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x213              [ CF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number `0xffffffff`. Secretly it subtracts: 10 − -1 = 11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa15f2` and is now `0x7ff639aa15f5`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 754, line 316: `je .main_Pop_Registers`

*branch if there is none*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f5 <main.main_Next+13>:    je     0x7ff639aa1613 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f7     <main.main_Next+15>
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x213              [ CF AF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa15f5` and is now `0x7ff639aa15f7`. The instruction is 2 bytes long (`74 1c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 754, line 317: `mov ecx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f7 <main.main_Next+15>:    mov    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f9     <main.main_Next+17>
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x213              [ CF AF IF ]
* rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 4 bytes from `eax` into `ecx`. The number is 10 (in hex `0xa`). Before, `ecx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xa`. `rip` was `0x7ff639aa15f7` and is now `0x7ff639aa15f9`. The instruction is 2 bytes long (`89 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 754, line 318: `call Obey`

*do it*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f9 <main.main_Next+17>:    call   0x7ff639aa1575 <Obey.Obey_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1575     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x213              [ CF AF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff639aa15fe    0x00007ffd15fe8c40
0x5ffe68:    0x00007ffd15fe8c40    0x00007ff639aa7040
0x5ffe78:    0x00007ffd15fe8c98    0x0000000000000001
0x5ffe88:    0x00007ff639aa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa15fe`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Obey`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff639aa15f9` and is now `0x7ff639aa1575`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `fe 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa15fe`.

#### Step 139 of 754, line 264: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1575 <Obey.Obey_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1579     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff639aa1575` and is now `0x7ff639aa1579`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 140 of 754, line 265: `mov eax, ecx`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa1579 <Obey.Obey_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa157b     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 10 (in hex `0xa`). The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff639aa1579` and is now `0x7ff639aa157b`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 754, line 266: `cmp eax, 't'`

*take?*

```text
(gdb) x/i $rip
=> 0x7ff639aa157b <Obey.Obey_Push_Registers+6>:    cmp    eax,0x74
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa157e     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x287              [ CF PF SF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 116 (in hex `0x74`). Secretly it subtracts: 10 − 116 = -106. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa157b` and is now `0x7ff639aa157e`. The instruction is 3 bytes long (`83 f8 74`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 754, line 267: `je .Obey_Take`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa157e <Obey.Obey_Push_Registers+9>:    je     0x7ff639aa15af <Obey.Obey_Take>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1580     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x287              [ CF PF SF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa157e` and is now `0x7ff639aa1580`. The instruction is 2 bytes long (`74 2f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 754, line 268: `cmp eax, 'b'`

*bag?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1580 <Obey.Obey_Push_Registers+11>:    cmp    eax,0x62
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1583     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 98 (in hex `0x62`). Secretly it subtracts: 10 − 98 = -88. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa1580` and is now `0x7ff639aa1583`. The instruction is 3 bytes long (`83 f8 62`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 754, line 269: `je .Obey_Bag`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa1583 <Obey.Obey_Push_Registers+14>:    je     0x7ff639aa15b6 <Obey.Obey_Bag>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1585     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x283              [ CF SF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1583` and is now `0x7ff639aa1585`. The instruction is 2 bytes long (`74 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 754, line 270: `mov ecx, 0`

*way to the north*

```text
(gdb) x/i $rip
=> 0x7ff639aa1585 <Obey.Obey_Push_Registers+16>:    mov    ecx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa158a     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x283              [ CF SF IF ]
* rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It puts the number `0` into `ecx`. That fills 4 bytes. Before, `ecx` held 10 (in hex `0xa`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa` and is now `0x0`. `rip` was `0x7ff639aa1585` and is now `0x7ff639aa158a`. The instruction is 5 bytes long (`b9 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 754, line 271: `cmp eax, 'n'`

*north?*

```text
(gdb) x/i $rip
=> 0x7ff639aa158a <Obey.Obey_Push_Registers+21>:    cmp    eax,0x6e
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa158d     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 110 (in hex `0x6e`). Secretly it subtracts: 10 − 110 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa158a` and is now `0x7ff639aa158d`. The instruction is 3 bytes long (`83 f8 6e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 754, line 272: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa158d <Obey.Obey_Push_Registers+24>:    je     0x7ff639aa15c9 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa158f     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa158d` and is now `0x7ff639aa158f`. The instruction is 2 bytes long (`74 3a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 754, line 273: `mov ecx, 1`

*way to the south*

```text
(gdb) x/i $rip
=> 0x7ff639aa158f <Obey.Obey_Push_Registers+26>:    mov    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1594     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x1                1                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It puts the number `1` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff639aa158f` and is now `0x7ff639aa1594`. The instruction is 5 bytes long (`b9 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 754, line 274: `cmp eax, 's'`

*south?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1594 <Obey.Obey_Push_Registers+31>:    cmp    eax,0x73
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1597     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                    * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 115 (in hex `0x73`). Secretly it subtracts: 10 − 115 = -105. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa1594` and is now `0x7ff639aa1597`. The instruction is 3 bytes long (`83 f8 73`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 754, line 275: `je .Obey_Walk`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa1597 <Obey.Obey_Push_Registers+34>:    je     0x7ff639aa15c9 <Obey.Obey_Walk>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1599     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x0                0                      eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1597` and is now `0x7ff639aa1599`. The instruction is 2 bytes long (`74 30`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 61 to 150 of the 754 steps of `adventure`.** You find all of them in the extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf).

---

## More Programs

The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) shows the steps of the other programs of this chapter, too: `drop` (996), `larger` (643), `locks` (996).

[Back to Week 46](WEEK046.md)
