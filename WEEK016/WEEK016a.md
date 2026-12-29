# Week 16a: Every Line and Every Step in GDB

This is the second notebook of [Week 16](WEEK016.md), *Your First Program: Watching the Processor Work in GDB*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 15a](../WEEK015/WEEK015a.md) has stopped. There you also find the source code of `copy`, and the way into `gdb`.

#### Step 3 of 4, line 32: `mov ecx, 99`

*put 99 into ecx*

```text
(gdb) x/i $rip
=> 0x7ff61eab1457 <main+7>:    mov    ecx,0x63
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x657190           6648208              * rip    0x7ff61eab145c     <main+12>
  rbx 0x7ff61eab7040     140695053234240        r9  0x653618           6632984                eflags 0x206              [ PF IF ]
* rcx 0x63               99                     r10 0xe37c29324136     250122406609206        cs     0x33               51
  rdx 0x64af90           6598544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64af90           6598544                es     0x2b               43
  rbp 0x7ff61eab7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x64de40           6610496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff61eab10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff61eab1460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 99 (in hex `0x63`) into `ecx`. That fills 4 bytes. Before, `ecx` held 30 (in hex `0x1e`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1e` and is now `0x63`. `rip` was `0x7ff61eab1457` and is now `0x7ff61eab145c`. The instruction is 5 bytes long (`b9 63 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 4, line 33: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff61eab145c <main+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x657190           6648208              * rip    0x7ff61eab10c9     <__tmainCRTStartup+…
  rbx 0x7ff61eab7040     140695053234240        r9  0x653618           6632984                eflags 0x206              [ PF IF ]
  rcx 0x63               99                     r10 0xe37c29324136     250122406609206        cs     0x33               51
  rdx 0x64af90           6598544                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x64af90           6598544                es     0x2b               43
  rbp 0x7ff61eab7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x64de40           6610496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff61eab1460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff61eab10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff61eab145c` and is now `0x7ff61eab10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 ab 1e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `swap.asm`: the source code

```nasm
;
; FILE: swap.asm
;
; DESCRIPTION:
; Swaps the numbers of two boxes with the help of a third box.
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
; @brief   Swaps eax and ecx.
;
; @details The box edx keeps one number safe during the swap.
;
; @param   None
; @retval  eax  the number that was in ecx
;
main:
.main_Start:
  mov       eax, 10                                             ; put 10 into eax
  mov       ecx, 20                                             ; put 20 into ecx
  mov       edx, eax                                            ; keep a copy of eax in edx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, edx                                            ; copy the kept number into ecx
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 12       | `global main`   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text` | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`         | The function `main` begins here. What it does: Swaps eax and ecx. |
| 29       | `.main_Start:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 10`   | It puts the number 10 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 20`   | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, eax`  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `mov eax, ecx`  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `mov ecx, edx`  | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 35       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `swap` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK016
PS> nasm -f win64 swap.asm
PS> gcc swap.obj -o swap.exe
PS> gdb -q .\swap.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6f89a1450 in main ()
(gdb) x/i $rip
=> 0x7ff6f89a1450 <main>:    mov    eax,0xa
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 16 swap
```

#### Step 1 of 6, line 30: `mov eax, 10`

*put 10 into eax*

```text
(gdb) x/i $rip
=> 0x7ff6f89a1450 <main>:    mov    eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r8  0x807190           8417680              * rip    0x7ff6f89a1455     <main+5>
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x165b9c39e487     24582718874759         cs     0x33               51
  rdx 0x7faf90           8368016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f89a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f89a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 10 (in hex `0xa`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf89a7170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6f89a7170` and is now `0xa`. `rip` was `0x7ff6f89a1450` and is now `0x7ff6f89a1455`. The instruction is 5 bytes long (`b8 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 6, line 31: `mov ecx, 20`

*put 20 into ecx*

```text
(gdb) x/i $rip
=> 0x7ff6f89a1455 <main+5>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x807190           8417680              * rip    0x7ff6f89a145a     <main+10>
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0x165b9c39e487     24582718874759         cs     0x33               51
  rdx 0x7faf90           8368016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f89a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f89a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x14`. `rip` was `0x7ff6f89a1455` and is now `0x7ff6f89a145a`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 6, line 32: `mov edx, eax`

*keep a copy of eax in edx*

```text
(gdb) x/i $rip
=> 0x7ff6f89a145a <main+10>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x807190           8417680              * rip    0x7ff6f89a145c     <main+12>
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x165b9c39e487     24582718874759         cs     0x33               51
* rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f89a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f89a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held `0x7faf90`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7faf90` and is now `0xa`. `rip` was `0x7ff6f89a145a` and is now `0x7ff6f89a145c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 6, line 33: `mov eax, ecx`

*copy ecx into eax*

```text
(gdb) x/i $rip
=> 0x7ff6f89a145c <main+12>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r8  0x807190           8417680              * rip    0x7ff6f89a145e     <main+14>
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x165b9c39e487     24582718874759         cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f89a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f89a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x14`. `rip` was `0x7ff6f89a145c` and is now `0x7ff6f89a145e`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 6, line 34: `mov ecx, edx`

*copy the kept number into ecx*

```text
(gdb) x/i $rip
=> 0x7ff6f89a145e <main+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x807190           8417680              * rip    0x7ff6f89a1460     <main+16>
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0x165b9c39e487     24582718874759         cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f89a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f89a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is 10 (in hex `0xa`). Before, `ecx` held 20 (in hex `0x14`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x14` and is now `0xa`. `rip` was `0x7ff6f89a145e` and is now `0x7ff6f89a1460`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 6, line 35: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6f89a1460 <main+16>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x807190           8417680              * rip    0x7ff6f89a10c9     <__tmainCRTStartup+…
  rbx 0x7ff6f89a7040     140698709553216        r9  0x803618           8402456                eflags 0x206              [ PF IF ]
  rcx 0xa                10                     r10 0x165b9c39e487     24582718874759         cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7faf90           8368016                es     0x2b               43
  rbp 0x7ff6f89a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7fde40           8379968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f89a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f89a10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6f89a1460` and is now `0x7ff6f89a10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9a f8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 3 to 4 of the 4 steps of `copy`.** You find all of them in the extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf).

---

## More Programs

The extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf) shows the steps of the other programs of this chapter, too: `birthday` (2), `chain` (4), `fixed` (3), `long` (7), `round` (8), `trace` (6).

[Back to Week 16](WEEK016.md)
