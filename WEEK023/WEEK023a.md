# Week 23a: Every Line and Every Step in GDB

This is the second notebook of [Week 23](WEEK023.md), *Debugging with GDB: Breakpoints, Registers, Memory and Crashes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `boxes.asm`: the source code

```nasm
;
; FILE: boxes.asm
;
; DESCRIPTION:
; A short program to look into with the debugger.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        1000                                                ; a number in memory

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves some numbers.
;
; @details Nothing appears on the screen. The debugger shows everything.
;
; @param   None
; @retval  eax  the result
;
main:
.main_Start:
  mov       eax, 40                                             ; put 40 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  add       eax, ecx                                            ; add both
  push      rax                                                 ; put the result on the stack
  add       [Number], eax                                       ; add it to the number in memory
  xor       eax, eax                                            ; clear eax
  pop       rax                                                 ; get the result back
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**            | **What it does**                                             |
| -------- | ------------------- | ------------------------------------------------------------ |
| 12       | `default rel`       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `global main`       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `section .data`     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 21       | `Number:`           | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 1000`           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 28       | `section .text`     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 38       | `main:`             | The function `main` begins here. What it does: Moves some numbers. |
| 39       | `.main_Start:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 40       | `mov eax, 40`       | It puts the number 40 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `mov ecx, 2`        | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 42       | `add eax, ecx`      | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 43       | `push rax`          | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 44       | `add [Number], eax` | It adds the number in `eax` to the memory at the place that is called `Number` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 45       | `xor eax, eax`      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `pop rax`           | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 47       | `ret`               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `boxes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK023
PS> nasm -f win64 boxes.asm
PS> gcc boxes.obj -o boxes.exe
PS> gdb -q .\boxes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff73c201450 in main ()
(gdb) x/i $rip
=> 0x7ff73c201450 <main>:    mov    eax,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 23 boxes
```

#### Step 1 of 8, line 40: `mov eax, 40`

*put 40 into eax*

```text
(gdb) x/i $rip
=> 0x7ff73c201450 <main>:    mov    eax,0x28
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r8  0x7e71f0           8286704              * rip    0x7ff73c201455     <main+5>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73c2010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c201470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0xe8    0x03    0x00    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `eax`. That fills 4 bytes. Before, `eax` held `0x3c207170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff73c207170` and is now `0x28`. `rip` was `0x7ff73c201450` and is now `0x7ff73c201455`. The instruction is 5 bytes long (`b8 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 8, line 41: `mov ecx, 2`

*put 2 into ecx*

```text
(gdb) x/i $rip
=> 0x7ff73c201455 <main+5>:    mov    ecx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r8  0x7e71f0           8286704              * rip    0x7ff73c20145a     <main+10>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640                eflags 0x206              [ PF IF ]
* rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73c2010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c201470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0xe8    0x03    0x00    0x00
```

- **What:** It puts the number `2` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff73c201455` and is now `0x7ff73c20145a`. The instruction is 5 bytes long (`b9 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 8, line 42: `add eax, ecx`

*add both*

```text
(gdb) x/i $rip
=> 0x7ff73c20145a <main+10>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x7e71f0           8286704              * rip    0x7ff73c20145c     <main+12>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640              * eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73c2010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c201470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0xe8    0x03    0x00    0x00
```

- **What:** `eax` held 40 (in hex `0x28`). `ecx` holds `2`. The processor calculates 40 + 2 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x28` and is now `0x2a`. `rip` was `0x7ff73c20145a` and is now `0x7ff73c20145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 8, line 43: `push rax`

*put the result on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c20145c <main+12>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x7e71f0           8286704              * rip    0x7ff73c20145d     <main+13>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640                eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x000000000000002a    0x00007ff73c2010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c201470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number 42 (in hex `0x2a`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff73c20145c` and is now `0x7ff73c20145d`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `2a 00 00 00 00 00 00 00`. As a number that is 42 (in hex `0x2a`).

#### Step 5 of 8, line 44: `add [Number], eax`

*add it to the number in memory*

```text
(gdb) x/i $rip
=> 0x7ff73c20145d <main+13>:    add    DWORD PTR [rip+0x1b9d],eax        # 0x7ff73c203000 <__data_start__>
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0xe8    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x7e71f0           8286704              * rip    0x7ff73c201463     <main+19>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640              * eflags 0x216              [ PF AF IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x000000000000002a    0x00007ff73c2010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c201470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0x12    0x04    0x00    0x00
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0x12    0x04    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff73c203000`. That is the place that we call `Number`. The memory at `[Number]` held 1000 (in hex `0x3e8`). `eax` holds 42 (in hex `0x2a`). The processor calculates 1000 + 42 = 1042 and puts the result into the memory at `[Number]`.
- **Registers:**  `rip` was `0x7ff73c20145d` and is now `0x7ff73c201463`. The instruction is 6 bytes long (`01 05 9d 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff73c203000` (`Number`) were `e8 03 00 00` and are now `12 04 00 00`. The lowest byte stands first. As a number that is 1042 (in hex `0x412`).

#### Step 6 of 8, line 45: `xor eax, eax`

*clear eax*

```text
(gdb) x/i $rip
=> 0x7ff73c201463 <main+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7e71f0           8286704              * rip    0x7ff73c201465     <main+21>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640              * eflags 0x246              [ PF ZF IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x000000000000002a    0x00007ff73c2010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c201470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0x12    0x04    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 42 (in hex `0x2a`).
- **Registers:**  `rax` was `0x2a` and is now `0x0`. `rip` was `0x7ff73c201463` and is now `0x7ff73c201465`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 8, line 46: `pop rax`

*get the result back*

```text
(gdb) x/i $rip
=> 0x7ff73c201465 <main+21>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x7e71f0           8286704              * rip    0x7ff73c201466     <main+22>
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640                eflags 0x246              [ PF ZF IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73c2010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c201470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0x12    0x04    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 42 (in hex `0x2a`). Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rax` was `0x0` and is now `0x2a`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff73c201465` and is now `0x7ff73c201466`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `2a 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 8 of 8, line 47: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff73c201466 <main+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x7e71f0           8286704              * rip    0x7ff73c2010c9     <__tmainCRTStartup+…
  rbx 0x7ff73c207040     140699842408512        r9  0x7e3718           8271640                eflags 0x246              [ PF ZF IF ]
  rcx 0x2                2                      r10 0x5d38b045eae4     102498056923876        cs     0x33               51
  rdx 0x7ddef0           8249072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7ddef0           8249072                es     0x2b               43
  rbp 0x7ff73c207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7dde70           8248944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c201470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff73c203000
0x7ff73c203000 <__data_start__>:    0x12    0x04    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73c2010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff73c201466` and is now `0x7ff73c2010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 20 3c f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [18-debugger.pdf](../textbook/steps/18-debugger.pdf) shows the steps of the other programs of this chapter, too: `found` (7), `hunt` (7), `nowhere` (2).

[Back to Week 23](WEEK023.md)
