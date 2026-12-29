# Week 1a: Every Line and Every Step in GDB

This is the second notebook of [Week 1](WEEK001.md), *Your Workshop: Installing NASM, GCC and an Editor and Running Your First Program*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `works.asm`: the source code

```nasm
;
; FILE: works.asm
;
; DESCRIPTION:
; Shows that all tools work.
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
Text:
  db        "The tools work.", 10, 0                            ; the words, a new line, the end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes one line on the screen.
;
; @details You will understand every line of it soon.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Show:
  lea       rcx, [Text]                                         ; load address of the words
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`               | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                       | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "The tools work.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                       | The function `main` begins here. What it does: Writes one line on the screen. |
| 41       | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `sub rsp, 40`                 | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.main_Show:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 44       | `lea rcx, [Text]`             | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 46       | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 47       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 48       | `add rsp, 40`                 | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 49       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `works` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK001
PS> nasm -f win64 works.asm
PS> gcc works.obj -o works.exe
PS> gdb -q .\works.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff66c291450 in main ()
(gdb) x/i $rip
=> 0x7ff66c291450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 1 works
```

#### Step 1 of 6, line 42: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff66c291450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff66c297170     140696353337712        r8  0x7cba20           8174112              * rip    0x7ff66c291454     <main.main_Show>
  rbx 0x7ff66c297040     140696353337408        r9  0x7cb778           8173432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfd1dc1d01625     278304247518757        cs     0x33               51
  rdx 0x7c86c0           8160960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66c297040
0x5ffe80:    0x0000000000000001    0x00007ff66c2910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff66c291450` and is now `0x7ff66c291454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 6, line 44: `lea rcx, [Text]`

*load address of the words*

```text
(gdb) x/i $rip
=> 0x7ff66c291454 <main.main_Show>:    lea    rcx,[rip+0x1ba5]        # 0x7ff66c293000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff66c297170     140696353337712        r8  0x7cba20           8174112              * rip    0x7ff66c29145b     <main.main_Show+7>
  rbx 0x7ff66c297040     140696353337408        r9  0x7cb778           8173432                eflags 0x206              [ PF IF ]
* rcx 0x7ff66c293000     140696353320960        r10 0xfd1dc1d01625     278304247518757        cs     0x33               51
  rdx 0x7c86c0           8160960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff66c297040
0x5ffe80:    0x0000000000000001    0x00007ff66c2910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff66c293000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff66c293000`. `rip` was `0x7ff66c291454` and is now `0x7ff66c29145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 6, line 45: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff66c29145b <main.main_Show+7>:    call   0x7ff66c2925c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66c291460     <main.main_Pop_Regi…
  rbx 0x7ff66c297040     140696353337408      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007c86c0
0x5ffe70:    0x00000000007cba20    0x00000000007cb778
0x5ffe80:    0x0000000000000001    0x00007ff66c2910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff66c297170` and is now `0x10`. `rcx` was `0x7ff66c293000` and is now `0x5ffdb0`. `rdx` was `0x7c86c0` and is now `0x10000`. `r8` was `0x7cba20` and is now `0x7ffffffffffffffc`. `r9` was `0x7cb778` and is now `0x2042`. `r10` was `0xfd1dc1d01625` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff66c29145b` and is now `0x7ff66c291460`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 6, line 47: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff66c291460 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66c291462     <main.main_Pop_Regi…
  rbx 0x7ff66c297040     140696353337408        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000007c86c0
0x5ffe70:    0x00000000007cba20    0x00000000007cb778
0x5ffe80:    0x0000000000000001    0x00007ff66c2910c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x7ff66c291460` and is now `0x7ff66c291462`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 6, line 48: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff66c291462 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66c291466     <main.main_Pop_Regi…
  rbx 0x7ff66c297040     140696353337408        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff66c2910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff66c291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff66c291462` and is now `0x7ff66c291466`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 6, line 49: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff66c291466 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66c2910c9     <__tmainCRTStartup+…
  rbx 0x7ff66c297040     140696353337408        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c86c0           8160960                es     0x2b               43
  rbp 0x7ff66c297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7c8650           8160848                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff66c291470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff66c293000
0x7ff66c293000 <__data_start__>:    0x54    0x68    0x65    0x20    0x74    0x6f    0x6f    0x6c
0x7ff66c293008 <__data_start__+8>:    0x73    0x20    0x77    0x6f    0x72    0x6b    0x2e    0x0a
0x7ff66c293010 <__data_start__+16>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff66c2910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff66c291466` and is now `0x7ff66c2910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 29 6c f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [01-workshop.pdf](../textbook/steps/01-workshop.pdf) shows the steps of the other programs of this chapter, too: `lines` (6).

[Back to Week 1](WEEK001.md)
