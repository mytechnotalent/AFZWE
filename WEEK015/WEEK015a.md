# Week 15a: Every Line and Every Step in GDB

This is the second notebook of [Week 15](WEEK015.md), *Your First Program: mov, ret and Building It Yourself*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `first.asm`: the source code

```nasm
;
; FILE: first.asm
;
; DESCRIPTION:
; My first program. It gives the number 42 to Windows and stops.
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
; @brief   Gives a number to Windows.
;
; @details Windows reads eax when the program ends.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  mov       eax, 42                                             ; put 42 into the box eax
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 12       | `global main`   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text` | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`         | The function `main` begins here. What it does: Gives a number to Windows. |
| 29       | `.main_Start:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 42`   | It puts the number 42 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `first` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK015
PS> nasm -f win64 first.asm
PS> gcc first.obj -o first.exe
PS> gdb -q .\first.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6dd761450 in main ()
(gdb) x/i $rip
=> 0x7ff6dd761450 <main>:    mov    eax,0x2a
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 15 first
```

#### Step 1 of 2, line 30: `mov eax, 42`

*put 42 into the box eax*

```text
(gdb) x/i $rip
=> 0x7ff6dd761450 <main>:    mov    eax,0x2a
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x7c71a0           8155552              * rip    0x7ff6dd761455     <main+5>
  rbx 0x7ff6dd767040     140698254209088        r9  0x7c3698           8140440                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfbbf648eccc3     276799444405443        cs     0x33               51
  rdx 0x7bded0           8117968                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bded0           8117968                es     0x2b               43
  rbp 0x7ff6dd767048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6dd7610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6dd761460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 42 (in hex `0x2a`) into `eax`. That fills 4 bytes. Before, `eax` held `0xdd767170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6dd767170` and is now `0x2a`. `rip` was `0x7ff6dd761450` and is now `0x7ff6dd761455`. The instruction is 5 bytes long (`b8 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 2, line 31: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6dd761455 <main+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x7c71a0           8155552              * rip    0x7ff6dd7610c9     <__tmainCRTStartup+…
  rbx 0x7ff6dd767040     140698254209088        r9  0x7c3698           8140440                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfbbf648eccc3     276799444405443        cs     0x33               51
  rdx 0x7bded0           8117968                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bded0           8117968                es     0x2b               43
  rbp 0x7ff6dd767048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6dd761460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dd7610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6dd761455` and is now `0x7ff6dd7610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 76 dd f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `twice.asm`: the source code

```nasm
;
; FILE: twice.asm
;
; DESCRIPTION:
; Puts two numbers into the same box.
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
; @brief   Shows that a box holds only one number.
;
; @details The second number replaces the first one.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       eax, 9                                              ; put 9 into eax
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 12       | `global main`   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text` | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`         | The function `main` begins here. What it does: Shows that a box holds only one number. |
| 29       | `.main_Start:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 5`    | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov eax, 9`    | It puts the number 9 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 32       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `twice` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK015
PS> nasm -f win64 twice.asm
PS> gcc twice.obj -o twice.exe
PS> gdb -q .\twice.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6a7261450 in main ()
(gdb) x/i $rip
=> 0x7ff6a7261450 <main>:    mov    eax,0x5
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 15 twice
```

#### Step 1 of 3, line 30: `mov eax, 5`

*put 5 into eax*

```text
(gdb) x/i $rip
=> 0x7ff6a7261450 <main>:    mov    eax,0x5
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x7d71a0           8221088              * rip    0x7ff6a7261455     <main+5>
  rbx 0x7ff6a7267040     140697342996544        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7759ee1859fa     131228130367994        cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff6a7267048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6a72610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6a7261460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `5` into `eax`. That fills 4 bytes. Before, `eax` held `0xa7267170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6a7267170` and is now `0x5`. `rip` was `0x7ff6a7261450` and is now `0x7ff6a7261455`. The instruction is 5 bytes long (`b8 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 3, line 31: `mov eax, 9`

*put 9 into eax*

```text
(gdb) x/i $rip
=> 0x7ff6a7261455 <main+5>:    mov    eax,0x9
(gdb) stepi
(gdb) info registers
* rax 0x9                9                      r8  0x7d71a0           8221088              * rip    0x7ff6a726145a     <main+10>
  rbx 0x7ff6a7267040     140697342996544        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7759ee1859fa     131228130367994        cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff6a7267048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6a72610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6a7261460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `9` into `eax`. That fills 4 bytes. Before, `eax` held `5`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5` and is now `0x9`. `rip` was `0x7ff6a7261455` and is now `0x7ff6a726145a`. The instruction is 5 bytes long (`b8 09 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 3, line 32: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6a726145a <main+10>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7d71a0           8221088              * rip    0x7ff6a72610c9     <__tmainCRTStartup+…
  rbx 0x7ff6a7267040     140697342996544        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7759ee1859fa     131228130367994        cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff6a7267048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a7261460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6a72610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6a726145a` and is now `0x7ff6a72610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 26 a7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `copy.asm`: the source code

```nasm
;
; FILE: copy.asm
;
; DESCRIPTION:
; Copies a number from one box to another.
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
; @brief   Shows that mov copies.
;
; @details A change of ecx after the copy does not change eax.
;
; @param   None
; @retval  eax  the copied number
;
main:
.main_Start:
  mov       ecx, 30                                             ; put 30 into ecx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, 99                                             ; put 99 into ecx
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 12       | `global main`   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text` | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`         | The function `main` begins here. What it does: Shows that mov copies. |
| 29       | `.main_Start:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov ecx, 30`   | It puts the number 30 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 31       | `mov eax, ecx`  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 32       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 33       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `copy` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK015
PS> nasm -f win64 copy.asm
PS> gcc copy.obj -o copy.exe
PS> gdb -q .\copy.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff61eab1450 in main ()
(gdb) x/i $rip
=> 0x7ff61eab1450 <main>:    mov    ecx,0x1e
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 15 copy
```

#### Step 1 of 4, line 30: `mov ecx, 30`

*put 30 into ecx*

```text
(gdb) x/i $rip
=> 0x7ff61eab1450 <main>:    mov    ecx,0x1e
(gdb) stepi
(gdb) info registers
  rax 0x7ff61eab7170     140695053234544        r8  0x657190           6648208              * rip    0x7ff61eab1455     <main+5>
  rbx 0x7ff61eab7040     140695053234240        r9  0x653618           6632984                eflags 0x206              [ PF IF ]
* rcx 0x1e               30                     r10 0xe37c29324136     250122406609206        cs     0x33               51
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

- **What:** It puts the number 30 (in hex `0x1e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x1e`. `rip` was `0x7ff61eab1450` and is now `0x7ff61eab1455`. The instruction is 5 bytes long (`b9 1e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 4, line 31: `mov eax, ecx`

*copy ecx into eax*

```text
(gdb) x/i $rip
=> 0x7ff61eab1455 <main+5>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x657190           6648208              * rip    0x7ff61eab1457     <main+7>
  rbx 0x7ff61eab7040     140695053234240        r9  0x653618           6632984                eflags 0x206              [ PF IF ]
  rcx 0x1e               30                     r10 0xe37c29324136     250122406609206        cs     0x33               51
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

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held `0x1eab7170`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff61eab7170` and is now `0x1e`. `rip` was `0x7ff61eab1455` and is now `0x7ff61eab1457`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 2 of the 4 steps of `copy`.** You find all of them in the extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf).

The other steps follow in [Week 16a](../WEEK016/WEEK016a.md).

---

## More Programs

The extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf) shows the steps of the other programs of this chapter, too: `birthday` (2), `chain` (4), `fixed` (3), `long` (7), `round` (8), `trace` (6).

[Back to Week 15](WEEK015.md)
