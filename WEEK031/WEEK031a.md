# Week 31a: Every Line and Every Step in GDB

This is the second notebook of [Week 31](WEEK031.md), *Comparing and Jumping: If, Else, And, Or and Jumps That Cost Nothing*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 30a](../WEEK030/WEEK030a.md) has stopped. There you also find the source code of `health`, and the way into `gdb`.

#### Step 10 of 17, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6d9961481 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9961483     <main.main_Pop_Regi…
  rbx 0x7ff6d9967040     140698189197376        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000758770
0x5ffe70:    0x000000000075bb60    0x000000000075b9c8
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xc` and is now `0x0`. `rip` was `0x7ff6d9961481` and is now `0x7ff6d9961483`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 17, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9961483 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9961487     <main.main_Pop_Regi…
  rbx 0x7ff6d9967040     140698189197376        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6d99610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6d9961490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6d9961483` and is now `0x7ff6d9961487`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 17, line 69: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6d9961487 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d99610c9     <__tmainCRTStartup+…
  rbx 0x7ff6d9967040     140698189197376        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758770           7702384                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x758700           7702272                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6d9961490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d99610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6d9961487` and is now `0x7ff6d99610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 96 d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+12
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 13 of 17, line 53: `jle .main_Defeated`

*branch if nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff6d996145c <main.main_Ask+3>:    jle    0x7ff6d9961475 <main.main_Defeated>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x65bb60           6667104              * rip    0x7ff6d9961475     <main.main_Defeated>
  rbx 0x7ff6d9967040     140698189197376        r9  0x65b9c8           6666696                eflags 0x242              [ ZF IF ]
  rcx 0x1                1                      r10 0x86535b2535fe     147692569572862        cs     0x33               51
  rdx 0x658770           6653808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658770           6653808                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x658700           6653696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Defeated`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d996145c` and is now `0x7ff6d9961475`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 17, line 63: `lea rcx, [Text_Defeated]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x7ff6d9961475 <main.main_Defeated>:    lea    rcx,[rip+0x1b84]        # 0x7ff6d9963000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x65bb60           6667104              * rip    0x7ff6d996147c     <main.main_Show>
  rbx 0x7ff6d9967040     140698189197376        r9  0x65b9c8           6666696                eflags 0x242              [ ZF IF ]
* rcx 0x7ff6d9963000     140698189180928        r10 0x86535b2535fe     147692569572862        cs     0x33               51
  rdx 0x658770           6653808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x658770           6653808                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x658700           6653696                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9963000` goes into `rcx`. This is the address of `Text_Defeated`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9963000`. `rip` was `0x7ff6d9961475` and is now `0x7ff6d996147c`. The instruction is 7 bytes long (`48 8d 0d 84 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 15 of 17, line 55: `jl .main_Careful`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x7ff6d9961461 <main.main_Ask+8>:    jl     0x7ff6d996146c <main.main_Careful>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6dbb60           7191392              * rip    0x7ff6d9961463     <main.main_Fine>
  rbx 0x7ff6d9967040     140698189197376        r9  0x6db9c8           7190984                eflags 0x213              [ CF AF IF ]
  rcx 0x1                1                      r10 0x78befdd373c0     132761697612736        cs     0x33               51
  rdx 0x6d8770           7178096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8770           7178096                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d8700           7177984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d9961461` and is now `0x7ff6d9961463`. The instruction is 2 bytes long (`7c 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 17, line 57: `lea rcx, [Text_Fine]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x7ff6d9961463 <main.main_Fine>:    lea    rcx,[rip+0x1bb6]        # 0x7ff6d9963020 <Text_Fine>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6dbb60           7191392              * rip    0x7ff6d996146a     <main.main_Fine+7>
  rbx 0x7ff6d9967040     140698189197376        r9  0x6db9c8           7190984                eflags 0x213              [ CF AF IF ]
* rcx 0x7ff6d9963020     140698189180960        r10 0x78befdd373c0     132761697612736        cs     0x33               51
  rdx 0x6d8770           7178096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8770           7178096                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d8700           7177984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9963020` goes into `rcx`. This is the address of `Text_Fine`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9963020`. `rip` was `0x7ff6d9961463` and is now `0x7ff6d996146a`. The instruction is 7 bytes long (`48 8d 0d b6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 17, line 58: `jmp .main_Show`

*skip the other parts*

```text
(gdb) x/i $rip
=> 0x7ff6d996146a <main.main_Fine+7>:    jmp    0x7ff6d996147c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x6dbb60           7191392              * rip    0x7ff6d996147c     <main.main_Show>
  rbx 0x7ff6d9967040     140698189197376        r9  0x6db9c8           7190984                eflags 0x213              [ CF AF IF ]
  rcx 0x7ff6d9963020     140698189180960        r10 0x78befdd373c0     132761697612736        cs     0x33               51
  rdx 0x6d8770           7178096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8770           7178096                es     0x2b               43
  rbp 0x7ff6d9967048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6d8700           7177984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9967040
0x5ffe80:    0x0000000000000001    0x00007ff6d99610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/47xb 0x7ff6d9963000
0x7ff6d9963000 <__data_start__>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963008 <__data_start__+8>:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x7ff6d9963010 <__data_start__+16>:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x7ff6d9963018 <Text_Careful+5>:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x7ff6d9963020 <Text_Fine>:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x7ff6d9963028 <Text_Fine+8>:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6d996146a` and is now `0x7ff6d996147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `shield.asm`: the source code

```nasm
;
; FILE: shield.asm
;
; DESCRIPTION:
; Subtracts damage, but never goes below 0.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the health after a hit to Windows.
;
; @details Without the jump the result would be -15.
;
; @param   None
; @retval  eax  the health
;
main:
.main_Start:
  mov       eax, 20                                             ; load the health
  sub       eax, 35                                             ; subtract the damage
  jns       .main_Done                                          ; branch if it is not below 0
  mov       eax, 0                                              ; stop at 0
.main_Done:
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 12       | `global main`    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`          | The function `main` begins here. What it does: Gives the health after a hit to Windows. |
| 29       | `.main_Start:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 20`    | It puts the number 20 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sub eax, 35`    | It subtracts the number 35 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `jns .main_Done` | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.main_Done`. If no, it simply goes on with the next line. |
| 33       | `mov eax, 0`     | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `.main_Done:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Done`. |
| 35       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `shield` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK031
PS> nasm -f win64 shield.asm
PS> gcc shield.obj -o shield.exe
PS> gdb -q .\shield.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff76fd41450 in main ()
(gdb) x/i $rip
=> 0x7ff76fd41450 <main>:    mov    eax,0x14
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 31 shield
```

#### Step 1 of 5, line 30: `mov eax, 20`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff76fd41450 <main>:    mov    eax,0x14
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r8  0x717190           7434640              * rip    0x7ff76fd41455     <main+5>
  rbx 0x7ff76fd47040     140700709843008        r9  0x713628           7419432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xe626ccd87b17     253054319885079        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff76fd47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff76fd410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff76fd41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 20 (in hex `0x14`) into `eax`. That fills 4 bytes. Before, `eax` held `0x6fd47170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff76fd47170` and is now `0x14`. `rip` was `0x7ff76fd41450` and is now `0x7ff76fd41455`. The instruction is 5 bytes long (`b8 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 5, line 31: `sub eax, 35`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x7ff76fd41455 <main+5>:    sub    eax,0x23
(gdb) stepi
(gdb) info registers
* rax 0xfffffff1         4294967281             r8  0x717190           7434640              * rip    0x7ff76fd41458     <main+8>
  rbx 0x7ff76fd47040     140700709843008        r9  0x713628           7419432              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xe626ccd87b17     253054319885079        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff76fd47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff76fd410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff76fd41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held 20 (in hex `0x14`). The processor calculates 20 − 35 = -15 and puts the result into `eax`.
- **Registers:**  `rax` was `0x14` and is now `0xfffffff1`. `rip` was `0x7ff76fd41455` and is now `0x7ff76fd41458`. The instruction is 3 bytes long (`83 e8 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 5, line 32: `jns .main_Done`

*branch if it is not below 0*

```text
(gdb) x/i $rip
=> 0x7ff76fd41458 <main+8>:    jns    0x7ff76fd4145f <main.main_Done>
(gdb) stepi
(gdb) info registers
  rax 0xfffffff1         4294967281             r8  0x717190           7434640              * rip    0x7ff76fd4145a     <main+10>
  rbx 0x7ff76fd47040     140700709843008        r9  0x713628           7419432                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xe626ccd87b17     253054319885079        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff76fd47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff76fd410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff76fd41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff76fd41458` and is now `0x7ff76fd4145a`. The instruction is 2 bytes long (`79 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 5, line 33: `mov eax, 0`

*stop at 0*

```text
(gdb) x/i $rip
=> 0x7ff76fd4145a <main+10>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x717190           7434640              * rip    0x7ff76fd4145f     <main.main_Done>
  rbx 0x7ff76fd47040     140700709843008        r9  0x713628           7419432                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xe626ccd87b17     253054319885079        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff76fd47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff76fd410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff76fd41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `0xfffffff1` (with a sign that is -15). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xfffffff1` and is now `0x0`. `rip` was `0x7ff76fd4145a` and is now `0x7ff76fd4145f`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 5, line 35: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff76fd4145f <main.main_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x717190           7434640              * rip    0x7ff76fd410c9     <__tmainCRTStartup+…
  rbx 0x7ff76fd47040     140700709843008        r9  0x713628           7419432                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xe626ccd87b17     253054319885079        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff76fd47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff76fd41460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff76fd410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff76fd4145f` and is now `0x7ff76fd410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d4 6f f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; A door that asks three questions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HAS_KEY                       equ 1                             ; 1 if the player has the key
IS_NEAR                       equ 0                             ; 1 if the player is near
LEVER                         equ 1                             ; 1 if the lever was pulled

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Open:
  db        "The door opens.", 10, 0                            ; line for yes
Text_Closed:
  db        "The door stays closed.", 10, 0                     ; line for no

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens if (key and near) or lever.
;
; @details Each question can end the search at once.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Lever:
  mov       eax, LEVER                                          ; load the first bit
  cmp       eax, 0                                              ; was the lever pulled?
  jne       .main_Open                                          ; yes, that is enough
.main_Key:
  mov       eax, HAS_KEY                                        ; load the second bit
  cmp       eax, 0                                              ; is there a key?
  je        .main_Closed                                        ; no, it can't open
.main_Near:
  mov       eax, IS_NEAR                                        ; load the third bit
  cmp       eax, 0                                              ; is the player near?
  je        .main_Closed                                        ; no, it can't open
.main_Open:
  lea       rcx, [Text_Open]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other part
.main_Closed:
  lea       rcx, [Text_Closed]                                  ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                             | **What it does**                                             |
| -------- | ------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                        | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                      | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                        | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `HAS_KEY equ 1`                      | It gives a number a name: `HAS_KEY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `IS_NEAR equ 0`                      | It gives a number a name: `IS_NEAR` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `LEVER equ 1`                        | It gives a number a name: `LEVER` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                      | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text_Open:`                         | A name for the memory that follows. In the code, `Text_Open` is the address of its first byte, and `[Text_Open]` is what lies there. |
| 28       | `db "The door opens.", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Closed:`                       | A name for the memory that follows. In the code, `Text_Closed` is the address of its first byte, and `[Text_Closed]` is what lies there. |
| 30       | `db "The door stays closed.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                      | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `main:`                              | The function `main` begins here. What it does: Opens if (key and near) or lever. |
| 47       | `.main_Push_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 48       | `sub rsp, 40`                        | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `.main_Lever:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lever`. |
| 50       | `mov eax, LEVER`                     | It puts the number `LEVER` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `cmp eax, 0`                         | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `jne .main_Open`                     | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 53       | `.main_Key:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Key`. |
| 54       | `mov eax, HAS_KEY`                   | It puts the number `HAS_KEY` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 55       | `cmp eax, 0`                         | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `je .main_Closed`                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Closed`. If no, it simply goes on with the next line. |
| 57       | `.main_Near:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Near`. |
| 58       | `mov eax, IS_NEAR`                   | It puts the number `IS_NEAR` (that is 0) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 59       | `cmp eax, 0`                         | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `je .main_Closed`                    | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Closed`. If no, it simply goes on with the next line. |
| 61       | `.main_Open:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 62       | `lea rcx, [Text_Open]`               | It works out the address of `Text_Open` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `jmp .main_Show`                     | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 64       | `.main_Closed:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Closed`. |
| 65       | `lea rcx, [Text_Closed]`             | It works out the address of `Text_Closed` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `.main_Show:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 67       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                       | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`                        | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `ret`                                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK031
PS> nasm -f win64 door.asm
PS> gcc door.obj -o door.exe
PS> gdb -q .\door.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff638fd1450 in main ()
(gdb) x/i $rip
=> 0x7ff638fd1450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 31 door
```

#### Step 1 of 18, line 48: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff638fd1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff638fd7170     140695494816112        r8  0x6cbb60           7125856              * rip    0x7ff638fd1454     <main.main_Lever>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff638fd1450` and is now `0x7ff638fd1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 18, line 50: `mov eax, LEVER`

*load the first bit*

```text
(gdb) x/i $rip
=> 0x7ff638fd1454 <main.main_Lever>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x6cbb60           7125856              * rip    0x7ff638fd1459     <main.main_Lever+5>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x38fd7170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff638fd7170` and is now `0x1`. `rip` was `0x7ff638fd1454` and is now `0x7ff638fd1459`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 18, line 51: `cmp eax, 0`

*was the lever pulled?*

```text
(gdb) x/i $rip
=> 0x7ff638fd1459 <main.main_Lever+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x6cbb60           7125856              * rip    0x7ff638fd145c     <main.main_Lever+8>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff638fd1459` and is now `0x7ff638fd145c`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 18, line 52: `jne .main_Open`

*yes, that is enough*

```text
(gdb) x/i $rip
=> 0x7ff638fd145c <main.main_Lever+8>:    jne    0x7ff638fd1472 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x6cbb60           7125856              * rip    0x7ff638fd1472     <main.main_Open>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff638fd145c` and is now `0x7ff638fd1472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 18, line 62: `lea rcx, [Text_Open]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x7ff638fd1472 <main.main_Open>:    lea    rcx,[rip+0x1b87]        # 0x7ff638fd3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x6cbb60           7125856              * rip    0x7ff638fd1479     <main.main_Open+7>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432                eflags 0x202              [ IF ]
* rcx 0x7ff638fd3000     140695494799360        r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff638fd3000` goes into `rcx`. This is the address of `Text_Open`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff638fd3000`. `rip` was `0x7ff638fd1472` and is now `0x7ff638fd1479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 18, line 63: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x7ff638fd1479 <main.main_Open+7>:    jmp    0x7ff638fd1482 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x6cbb60           7125856              * rip    0x7ff638fd1482     <main.main_Show>
  rbx 0x7ff638fd7040     140695494815808        r9  0x6cb9b8           7125432                eflags 0x202              [ IF ]
  rcx 0x7ff638fd3000     140695494799360        r10 0x2a1bc3805fb3     46298732453811         cs     0x33               51
  rdx 0x6c8760           7112544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff638fd1479` and is now `0x7ff638fd1482`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 18, line 67: `call printf`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x7ff638fd1482 <main.main_Show>:    call   0x7ff638fd25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff638fd1487     <main.main_Pop_Regi…
  rbx 0x7ff638fd7040     140695494815808      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006c8760
0x5ffe70:    0x00000000006cbb60    0x00000000006cb9b8
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x10`. `rcx` was `0x7ff638fd3000` and is now `0x5ffdb0`. `rdx` was `0x6c8760` and is now `0x10000`. `r8` was `0x6cbb60` and is now `0x7ffffffffffffffc`. `r9` was `0x6cb9b8` and is now `0x2042`. `r10` was `0x2a1bc3805fb3` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff638fd1482` and is now `0x7ff638fd1487`. The instruction is 5 bytes long (`e8 59 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 18, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff638fd1487 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff638fd1489     <main.main_Pop_Regi…
  rbx 0x7ff638fd7040     140695494815808        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000006c8760
0x5ffe70:    0x00000000006cbb60    0x00000000006cb9b8
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x7ff638fd1487` and is now `0x7ff638fd1489`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 18, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff638fd1489 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff638fd148d     <main.main_Pop_Regi…
  rbx 0x7ff638fd7040     140695494815808        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff638fd10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff638fd1490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff638fd1489` and is now `0x7ff638fd148d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 10 of 18, line 71: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff638fd148d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff638fd10c9     <__tmainCRTStartup+…
  rbx 0x7ff638fd7040     140695494815808        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8760           7112544                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6c86f0           7112432                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff638fd1490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff638fd10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff638fd148d` and is now `0x7ff638fd10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 fd 38 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+12
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 11 of 18, line 52: `jne .main_Open`

*yes, that is enough*

```text
(gdb) x/i $rip
=> 0x7ff638fd145c <main.main_Lever+8>:    jne    0x7ff638fd1472 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x65bb60           6667104              * rip    0x7ff638fd145e     <main.main_Key>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x242              [ ZF IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff638fd145c` and is now `0x7ff638fd145e`. The instruction is 2 bytes long (`75 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 18, line 54: `mov eax, HAS_KEY`

*load the second bit*

```text
(gdb) x/i $rip
=> 0x7ff638fd145e <main.main_Key>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x65bb60           6667104              * rip    0x7ff638fd1463     <main.main_Key+5>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x242              [ ZF IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff638fd145e` and is now `0x7ff638fd1463`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 18, line 55: `cmp eax, 0`

*is there a key?*

```text
(gdb) x/i $rip
=> 0x7ff638fd1463 <main.main_Key+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x65bb60           6667104              * rip    0x7ff638fd1466     <main.main_Key+8>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff638fd1463` and is now `0x7ff638fd1466`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 18, line 56: `je .main_Closed`

*no, it can't open*

```text
(gdb) x/i $rip
=> 0x7ff638fd1466 <main.main_Key+8>:    je     0x7ff638fd147b <main.main_Closed>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x65bb60           6667104              * rip    0x7ff638fd1468     <main.main_Near>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff638fd1466` and is now `0x7ff638fd1468`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 18, line 58: `mov eax, IS_NEAR`

*load the third bit*

```text
(gdb) x/i $rip
=> 0x7ff638fd1468 <main.main_Near>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x65bb60           6667104              * rip    0x7ff638fd146d     <main.main_Near+5>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff638fd1468` and is now `0x7ff638fd146d`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 18, line 59: `cmp eax, 0`

*is the player near?*

```text
(gdb) x/i $rip
=> 0x7ff638fd146d <main.main_Near+5>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x65bb60           6667104              * rip    0x7ff638fd1470     <main.main_Near+8>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff638fd146d` and is now `0x7ff638fd1470`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 18, line 60: `je .main_Closed`

*no, it can't open*

```text
(gdb) x/i $rip
=> 0x7ff638fd1470 <main.main_Near+8>:    je     0x7ff638fd147b <main.main_Closed>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x65bb60           6667104              * rip    0x7ff638fd147b     <main.main_Closed>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Closed`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff638fd1470` and is now `0x7ff638fd147b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 18, line 65: `lea rcx, [Text_Closed]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x7ff638fd147b <main.main_Closed>:    lea    rcx,[rip+0x1b8f]        # 0x7ff638fd3011 <Text_Closed>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x65bb60           6667104              * rip    0x7ff638fd1482     <main.main_Show>
  rbx 0x7ff638fd7040     140695494815808        r9  0x65b9b8           6666680                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff638fd3011     140695494799377        r10 0x6d096310c97e     119887084177790        cs     0x33               51
  rdx 0x658760           6653792                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x658760           6653792                es     0x2b               43
  rbp 0x7ff638fd7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6586f0           6653680                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff638fd7040
0x5ffe80:    0x0000000000000001    0x00007ff638fd10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/41xb 0x7ff638fd3000
0x7ff638fd3000 <__data_start__>:    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f    0x72
0x7ff638fd3008 <__data_start__+8>:    0x20    0x6f    0x70    0x65    0x6e    0x73    0x2e    0x0a
0x7ff638fd3010 <__data_start__+16>:    0x00    0x54    0x68    0x65    0x20    0x64    0x6f    0x6f
0x7ff638fd3018 <Text_Closed+7>:    0x72    0x20    0x73    0x74    0x61    0x79    0x73    0x20
0x7ff638fd3020 <Text_Closed+15>:    0x63    0x6c    0x6f    0x73    0x65    0x64    0x2e    0x0a
0x7ff638fd3028 <Text_Closed+23>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff638fd3011` goes into `rcx`. This is the address of `Text_Closed`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff638fd3011`. `rip` was `0x7ff638fd147b` and is now `0x7ff638fd1482`. The instruction is 7 bytes long (`48 8d 0d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `nojump.asm`: the source code

```nasm
;
; FILE: nojump.asm
;
; DESCRIPTION:
; Chooses the larger number without a jump.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the larger one of two numbers to Windows.
;
; @details cmovl copies only if the comparison said less.
;
; @param   None
; @retval  eax  the larger number
;
main:
.main_Start:
  mov       eax, 12                                             ; load the first number
  mov       ecx, 30                                             ; load the second number
  cmp       eax, ecx                                            ; compare both numbers
  cmovl     eax, ecx                                            ; copy the second one if larger
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 12       | `global main`    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`          | The function `main` begins here. What it does: Gives the larger one of two numbers to Windows. |
| 29       | `.main_Start:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 12`    | It puts the number 12 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 30`    | It puts the number 30 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `cmp eax, ecx`   | It compares the number in `eax` (4 bytes) with the number in `ecx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 33       | `cmovl eax, ecx` | It copies the number in `ecx` into `eax`, but only if the first number was less than the second, with a sign (SF and OF are different). If not, `eax` keeps its number. There is no jump. No flag changes. |
| 34       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `nojump` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK031
PS> nasm -f win64 nojump.asm
PS> gcc nojump.obj -o nojump.exe
PS> gdb -q .\nojump.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d9a41450 in main ()
(gdb) x/i $rip
=> 0x7ff7d9a41450 <main>:    mov    eax,0xc
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 31 nojump
```

#### Step 1 of 5, line 30: `mov eax, 12`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7d9a41450 <main>:    mov    eax,0xc
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0x6b7190           7041424              * rip    0x7ff7d9a41455     <main+5>
  rbx 0x7ff7d9a47040     140702485082176        r9  0x6b3628           7026216                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3f48a9c71c01     69581318593537         cs     0x33               51
  rdx 0x6aaf90           6991760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6aaf90           6991760                es     0x2b               43
  rbp 0x7ff7d9a47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x6ade50           7003728                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d9a410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d9a41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 12 (in hex `0xc`) into `eax`. That fills 4 bytes. Before, `eax` held `0xd9a47170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7d9a47170` and is now `0xc`. `rip` was `0x7ff7d9a41450` and is now `0x7ff7d9a41455`. The instruction is 5 bytes long (`b8 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 5, line 31: `mov ecx, 30`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7d9a41455 <main+5>:    mov    ecx,0x1e
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x6b7190           7041424              * rip    0x7ff7d9a4145a     <main+10>
  rbx 0x7ff7d9a47040     140702485082176        r9  0x6b3628           7026216                eflags 0x206              [ PF IF ]
* rcx 0x1e               30                     r10 0x3f48a9c71c01     69581318593537         cs     0x33               51
  rdx 0x6aaf90           6991760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6aaf90           6991760                es     0x2b               43
  rbp 0x7ff7d9a47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x6ade50           7003728                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d9a410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d9a41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 30 (in hex `0x1e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x1e`. `rip` was `0x7ff7d9a41455` and is now `0x7ff7d9a4145a`. The instruction is 5 bytes long (`b9 1e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 5, line 32: `cmp eax, ecx`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff7d9a4145a <main+10>:    cmp    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x6b7190           7041424              * rip    0x7ff7d9a4145c     <main+12>
  rbx 0x7ff7d9a47040     140702485082176        r9  0x6b3628           7026216              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x3f48a9c71c01     69581318593537         cs     0x33               51
  rdx 0x6aaf90           6991760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6aaf90           6991760                es     0x2b               43
  rbp 0x7ff7d9a47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x6ade50           7003728                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d9a410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d9a41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `cmp` compares `eax`, which holds 12 (in hex `0xc`), with `ecx`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 12 − 30 = -18. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d9a4145a` and is now `0x7ff7d9a4145c`. The instruction is 2 bytes long (`39 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 5, line 33: `cmovl eax, ecx`

*copy the second one if larger*

```text
(gdb) x/i $rip
=> 0x7ff7d9a4145c <main+12>:    cmovl  eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x6b7190           7041424              * rip    0x7ff7d9a4145f     <main+15>
  rbx 0x7ff7d9a47040     140702485082176        r9  0x6b3628           7026216                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x3f48a9c71c01     69581318593537         cs     0x33               51
  rdx 0x6aaf90           6991760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6aaf90           6991760                es     0x2b               43
  rbp 0x7ff7d9a47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x6ade50           7003728                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d9a410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d9a41460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. The answer is yes, so it copies 30 (in hex `0x1e`) from `ecx` into `eax`.
- **Registers:**  `rax` was `0xc` and is now `0x1e`. `rip` was `0x7ff7d9a4145c` and is now `0x7ff7d9a4145f`. The instruction is 3 bytes long (`0f 4c c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 5, line 34: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d9a4145f <main+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x6b7190           7041424              * rip    0x7ff7d9a410c9     <__tmainCRTStartup+…
  rbx 0x7ff7d9a47040     140702485082176        r9  0x6b3628           7026216                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x3f48a9c71c01     69581318593537         cs     0x33               51
  rdx 0x6aaf90           6991760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x6aaf90           6991760                es     0x2b               43
  rbp 0x7ff7d9a47048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6ade50           7003728                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d9a41460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d9a410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d9a4145f` and is now `0x7ff7d9a410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 a4 d9 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 10 to 17 of the 17 steps of `health`.** You find all of them in the extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf).

---

## More Programs

The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) shows the steps of the other programs of this chapter, too: `between` (8), `broken` (6), `fall` (6), `fixed` (7), `gaps` (7), `largest` (11), `leap` (18), `order` (6), `path` (10), `screen` (10).

[Back to Week 31](WEEK031.md)
