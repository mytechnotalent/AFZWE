# Week 74a: Every Line and Every Step in GDB

This is the second notebook of [Week 74](WEEK074.md), *Vectors: Length, Dot Product and Cross Product*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `unit.asm`: the source code

```nasm
;
; FILE: unit.asm
;
; DESCRIPTION:
; Solution: makes arrows that are one unit long.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Length                                                   ; measures the length of an arrow
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %5.0f   ->  %6.3f %6.3f", 10, 0              ; one line
Ways:
  dd        30.0, 40.0, 5.0, 0.0                                ; X and Y of two arrows
  dd        -2.0, 2.0, 0.0, -900.0                              ; and two more
Ways_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Short_X:
  resd      1                                                   ; X of the short arrow
Short_Y:
  resd      1                                                   ; Y of the short arrow

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides four arrows by their length.
;
; @details The direction stays, only the length changes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rbx, [Ways]                                         ; begin with the first arrow
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Length                                              ; how long is it?
  movss     xmm1, [rbx]                                         ; load X
  divss     xmm1, xmm0                                          ; divide it by the length
  movss     [Short_X], xmm1                                     ; keep it
  movss     xmm1, [rbx+4]                                       ; load Y
  divss     xmm1, xmm0                                          ; divide it by the length
  movss     [Short_Y], xmm1                                     ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; X with 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; Y with 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Short_X]                                     ; the new X with 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  cvtss2sd  xmm0, [Short_Y]                                     ; the new Y with 64 bits
  movsd     [rsp+32], xmm0                                      ; it is place 5
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next arrow
  lea       rax, [Ways_End]                                     ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                 | **What it does**                                             |
| -------- | ---------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                  | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Length`                          | `Length` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                          | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Form:`                                  | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 27       | `db "%5.0f %5.0f -> %6.3f %6.3f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `Ways:`                                  | A name for the memory that follows. In the code, `Ways` is the address of its first byte, and `[Ways]` is what lies there. |
| 29       | `dd 30.0, 40.0, 5.0, 0.0`                | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 30       | `dd -2.0, 2.0, 0.0, -900.0`              | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 31       | `Ways_End:`                              | A name for the memory that follows. In the code, `Ways_End` is the address of its first byte, and `[Ways_End]` is what lies there. |
| 37       | `section .bss`                           | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Short_X:`                               | A name for the memory that follows. In the code, `Short_X` is the address of its first byte, and `[Short_X]` is what lies there. |
| 39       | `resd 1`                                 | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 40       | `Short_Y:`                               | A name for the memory that follows. In the code, `Short_Y` is the address of its first byte, and `[Short_Y]` is what lies there. |
| 41       | `resd 1`                                 | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 47       | `section .text`                          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `main:`                                  | The function `main` begins here. What it does: Divides four arrows by their length. |
| 58       | `.main_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 59       | `push rbx`                               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 60       | `sub rsp, 48`                            | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 61       | `lea rbx, [Ways]`                        | It works out the address of `Ways` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `.main_Next:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 63       | `movss xmm0, [rbx]`                      | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 64       | `movss xmm1, [rbx+4]`                    | It reads a float (4 bytes) from the memory at the address in `rbx` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 65       | `call Length`                            | It calls the function `Length`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Length`. When `Length` is done, its `ret` comes back to the next line. What `Length` does: Measures the length of an arrow. |
| 66       | `movss xmm1, [rbx]`                      | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 67       | `divss xmm1, xmm0`                       | It divides `xmm1` by the number in `xmm0`. These are floats. The result stays in `xmm1`. No flag changes. |
| 68       | `movss [Short_X], xmm1`                  | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Short_X`. No flag changes. |
| 69       | `movss xmm1, [rbx+4]`                    | It reads a float (4 bytes) from the memory at the address in `rbx` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 70       | `divss xmm1, xmm0`                       | It divides `xmm1` by the number in `xmm0`. These are floats. The result stays in `xmm1`. No flag changes. |
| 71       | `movss [Short_Y], xmm1`                  | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Short_Y`. No flag changes. |
| 72       | `lea rcx, [Form]`                        | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `cvtss2sd xmm1, [rbx]`                   | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm1`. No flag changes. |
| 74       | `movq rdx, xmm1`                         | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 75       | `cvtss2sd xmm2, [rbx+4]`                 | It makes a double from the float: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `xmm2`. No flag changes. |
| 76       | `movq r8, xmm2`                          | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 77       | `cvtss2sd xmm3, [Short_X]`               | It makes a double from the float: it takes the number in memory at the place that is called `Short_X` and puts the result into `xmm3`. No flag changes. |
| 78       | `movq r9, xmm3`                          | It copies 64 bits from `xmm3` into `r9`, just as they are. Nothing is converted. No flag changes. |
| 79       | `cvtss2sd xmm0, [Short_Y]`               | It makes a double from the float: it takes the number in memory at the place that is called `Short_Y` and puts the result into `xmm0`. No flag changes. |
| 80       | `movsd [rsp+32], xmm0`                   | It copies the double (8 bytes) in `xmm0` into the memory at the address in `rsp` plus 32. No flag changes. |
| 81       | `call printf`                            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 82       | `add rbx, 8`                             | It adds the number 8 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 83       | `lea rax, [Ways_End]`                    | It works out the address of `Ways_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 84       | `cmp rbx, rax`                           | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `jb .main_Next`                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 86       | `.main_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 87       | `xor eax, eax`                           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 88       | `add rsp, 48`                            | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 89       | `pop rbx`                                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 90       | `ret`                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `unit` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK074
PS> ..\engine\build.ps1 unit
Built: unit.exe
PS> gdb -q .\unit.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff627651450 in main ()
(gdb) x/i $rip
=> 0x7ff627651450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 74 unit
```

#### Step 1 of 99, line 59: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff627651450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651451     <main+1>
  rbx 0x7ff6279e3490     140695203361936        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff627768100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6279e3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff627651450` and is now `0x7ff627651451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 9e 27 f6 7f 00 00`. As a number that is `0x7ff6279e3490`.

#### Step 2 of 99, line 60: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff627651451 <main+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651455     <main+5>
  rbx 0x7ff6279e3490     140695203361936        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 48 = 6291024 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe50`. `rip` was `0x7ff627651451` and is now `0x7ff627651455`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 99, line 61: `lea rbx, [Ways]`

*begin with the first arrow*

```text
(gdb) x/i $rip
=> 0x7ff627651455 <main+5>:    lea    rbx,[rip+0x119bc3]        # 0x7ff62776b01f <Ways>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765145c     <main.main_Next>
* rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b01f` goes into `rbx`. This is the address of `Ways`.
- **Registers:**  `rbx` was `0x7ff6279e3490` and is now `0x7ff62776b01f`. `rip` was `0x7ff627651455` and is now `0x7ff62765145c`. The instruction is 7 bytes long (`48 8d 1d c3 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 99, line 63: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765145c <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651460     <main.main_Next+4>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. That is the address: `0x7ff62776b01f`. That is the place that we call `Ways`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765145c` and is now `0x7ff627651460`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b01f` (`Ways`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 5 of 99, line 64: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff627651460 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651465     <main.main_Next+9>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. It calculates `rbx+0x4` and gets `0x7ff62776b023`. That is the place that we call `Ways+4`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff627651460` and is now `0x7ff627651465`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b023` (`Ways+4`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 6 of 99, line 65: `call Length`

*how long is it?*

```text
(gdb) x/i $rip
=> 0x7ff627651465 <main.main_Next+9>:    call   0x7ff6276544b0 <Length>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765146a     <main.main_Next+14>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x44c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x44c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44c80000, 0x0, 0x0, 0x0}, v2_double = {0x44c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x44c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x44c80000, 0x0}, uint128 = 0x44c80000}
```

- **What:** It calls a function that we did not write: `Length`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 50. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff627651465` and is now `0x7ff62765146a`. The instruction is 5 bytes long (`e8 46 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 99, line 66: `movss xmm1, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765146a <main.main_Next+14>:    movss  xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765146e     <main.main_Next+18>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. That is the address: `0x7ff62776b01f`. That is the place that we call `Ways`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm1`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765146a` and is now `0x7ff62765146e`. The instruction is 4 bytes long (`f3 0f 10 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b01f` (`Ways`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 8 of 99, line 67: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765146e <main.main_Next+18>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651472     <main.main_Next+22>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f19999a, 0x0, 0x0, 0x0}, v2_double = {0x3f19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f19999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f19999a, 0x0}, uint128 = 0x3f19999a}
```

- **What:** It calculates with the lowest float of each register: 30 : 50 = 0.6. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765146e` and is now `0x7ff627651472`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 99, line 68: `movss [Short_X], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651472 <main.main_Next+22>:    movss  DWORD PTR [rip+0x16ebb6],xmm1        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765147a     <main.main_Next+30>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x9a    0x99    0x19    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f19999a, 0x0, 0x0, 0x0}, v2_double = {0x3f19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f19999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f19999a, 0x0}, uint128 = 0x3f19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_X]`. The number is 0.6.
- **Registers:**  `rip` was `0x7ff627651472` and is now `0x7ff62765147a`. The instruction is 8 bytes long (`f3 0f 11 0d b6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0030` were `00 00 00 00` and are now `9a 99 19 3f`. The lowest byte stands first. As a float that is 0.6.

#### Step 10 of 99, line 69: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff62765147a <main.main_Next+30>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765147f     <main.main_Next+35>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. It calculates `rbx+0x4` and gets `0x7ff62776b023`. That is the place that we call `Ways+4`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765147a` and is now `0x7ff62765147f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b023` (`Ways+4`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 11 of 99, line 70: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765147f <main.main_Next+35>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651483     <main.main_Next+39>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** It calculates with the lowest float of each register: 40 : 50 = 0.8. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765147f` and is now `0x7ff627651483`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 99, line 71: `movss [Short_Y], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651483 <main.main_Next+39>:    movss  DWORD PTR [rip+0x16eba9],xmm1        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765148b     <main.main_Next+47>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xcd    0xcc    0x4c    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_Y]`. The number is 0.8.
- **Registers:**  `rip` was `0x7ff627651483` and is now `0x7ff62765148b`. The instruction is 8 bytes long (`f3 0f 11 0d a9 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0034` were `00 00 00 00` and are now `cd cc 4c 3f`. The lowest byte stands first. As a float that is 0.8.

#### Step 13 of 99, line 72: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff62765148b <main.main_Next+47>:    lea    rcx,[rip+0x119b6e]        # 0x7ff62776b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651492     <main.main_Next+54>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
* rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff62776b000`. `rip` was `0x7ff62765148b` and is now `0x7ff627651492`. The instruction is 7 bytes long (`48 8d 0d 6e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 99, line 73: `cvtss2sd xmm1, [rbx]`

*X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff627651492 <main.main_Next+54>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff627651496     <main.main_Next+58>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x788a30           7899696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b01f
0x7ff62776b01f <Ways>:    0x00    0x00    0xf0    0x41
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. That is the address: `0x7ff62776b01f`. That is the place that we call `Ways`. It makes a double (8 bytes) from the float 30. The result is 30. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff627651492` and is now `0x7ff627651496`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b01f` (`Ways`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 15 of 99, line 74: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff627651496 <main.main_Next+58>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff62765149b     <main.main_Next+63>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
* rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x403e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x788a30` and is now `0x403e000000000000`. `rip` was `0x7ff627651496` and is now `0x7ff62765149b`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 99, line 75: `cvtss2sd xmm2, [rbx+4]`

*Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff62765149b <main.main_Next+63>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x78e7e0           7923680              * rip    0x7ff6276514a0     <main.main_Next+68>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b023
0x7ff62776b023 <Ways+4>:    0x00    0x00    0x20    0x42
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v8_half = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v4_float = {0x0, 0x40440000, 0x5c0063, 0x5c0074}, v2_double = {0x4044000000000000, 0x5c0074005c0063}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x44, 0x40, 0x63, 0x0, 0x5c, 0x0, 0x74, 0x0, 0x5c, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v4_int32 = {0x0, 0x40440000, 0x5c0063, 0x5c0074}, v2_int64 = {0x4044000000000000, 0x5c0074005c0063}, uint128 = 0x5c0074005c00634044000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b01f`. It calculates `rbx+0x4` and gets `0x7ff62776b023`. That is the place that we call `Ways+4`. It makes a double (8 bytes) from the float 40. The result is 40. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff62765149b` and is now `0x7ff6276514a0`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b023` (`Ways+4`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 17 of 99, line 76: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514a0 <main.main_Next+68>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256      * r8  0x4044000000000000 4630826316843712512  * rip    0x7ff6276514a5     <main.main_Next+73>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v8_half = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v4_float = {0x0, 0x40440000, 0x5c0063, 0x5c0074}, v2_double = {0x4044000000000000, 0x5c0074005c0063}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x44, 0x40, 0x63, 0x0, 0x5c, 0x0, 0x74, 0x0, 0x5c, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4044, 0x63, 0x5c, 0x74, 0x5c}, v4_int32 = {0x0, 0x40440000, 0x5c0063, 0x5c0074}, v2_int64 = {0x4044000000000000, 0x5c0074005c0063}, uint128 = 0x5c0074005c00634044000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4044000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x78e7e0` and is now `0x4044000000000000`. `rip` was `0x7ff6276514a0` and is now `0x7ff6276514a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 99, line 77: `cvtss2sd xmm3, [Short_X]`

*the new X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514a5 <main.main_Next+73>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb83]        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x9a    0x99    0x19    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x4044000000000000 4630826316843712512  * rip    0x7ff6276514ad     <main.main_Next+81>
  rbx 0x7ff62776b01f     140695200772127        r9  0x789b88           7904136                eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x9a    0x99    0x19    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v8_half = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v4_float = {0x40000000, 0x3fe33333, 0x39005f, 0x750068}, v2_double = {0x3fe3333340000000, 0x7500680039005f}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x33, 0x33, 0xe3, 0x3f, 0x5f, 0x0, 0x39, 0x0, 0x68, 0x0, 0x75, 0x0}, v8_int16 = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v4_int32 = {0x40000000, 0x3fe33333, 0x39005f, 0x750068}, v2_int64 = {0x3fe3333340000000, 0x7500680039005f}, uint128 = 0x7500680039005f3fe3333340000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It makes a double (8 bytes) from the float 0.6. The result is 0.6000000238. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514a5` and is now `0x7ff6276514ad`. The instruction is 8 bytes long (`f3 0f 5a 1d 83 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0030`: `9a 99 19 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.6.

#### Step 19 of 99, line 78: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514ad <main.main_Next+81>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x4044000000000000 4630826316843712512  * rip    0x7ff6276514b2     <main.main_Next+86>
  rbx 0x7ff62776b01f     140695200772127      * r9  0x3fe3333340000000 4603579539312869376    eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v8_half = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v4_float = {0x40000000, 0x3fe33333, 0x39005f, 0x750068}, v2_double = {0x3fe3333340000000, 0x7500680039005f}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x33, 0x33, 0xe3, 0x3f, 0x5f, 0x0, 0x39, 0x0, 0x68, 0x0, 0x75, 0x0}, v8_int16 = {0x0, 0x4000, 0x3333, 0x3fe3, 0x5f, 0x39, 0x68, 0x75}, v4_int32 = {0x40000000, 0x3fe33333, 0x39005f, 0x750068}, v2_int64 = {0x3fe3333340000000, 0x7500680039005f}, uint128 = 0x7500680039005f3fe3333340000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3fe3333340000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x789b88` and is now `0x3fe3333340000000`. `rip` was `0x7ff6276514ad` and is now `0x7ff6276514b2`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 99, line 79: `cvtss2sd xmm0, [Short_Y]`

*the new Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514b2 <main.main_Next+86>:    cvtss2sd xmm0,DWORD PTR [rip+0x16eb7a]        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x4044000000000000 4630826316843712512  * rip    0x7ff6276514ba     <main.main_Next+94>
  rbx 0x7ff62776b01f     140695200772127        r9  0x3fe3333340000000 4603579539312869376    eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xcd    0xcc    0x4c    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa0000000, 0x3fe99999, 0x0, 0x0}, v2_double = {0x3fe99999a0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xa0, 0x99, 0x99, 0xe9, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa0000000, 0x3fe99999, 0x0, 0x0}, v2_int64 = {0x3fe99999a0000000, 0x0}, uint128 = 0x3fe99999a0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It makes a double (8 bytes) from the float 0.8. The result is 0.8000000119. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514b2` and is now `0x7ff6276514ba`. The instruction is 8 bytes long (`f3 0f 5a 05 7a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0034`: `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 21 of 99, line 80: `movsd [rsp+32], xmm0`

*it is place 5*

```text
(gdb) x/i $rip
=> 0x7ff6276514ba <main.main_Next+94>:    movsd  QWORD PTR [rsp+0x20],xmm0
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6279e35d0     140695203362256        r8  0x4044000000000000 4630826316843712512  * rip    0x7ff6276514c0     <main.main_Next+100>
  rbx 0x7ff62776b01f     140695200772127        r9  0x3fe3333340000000 4603579539312869376    eflags 0x206              [ PF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x6b8a3456054a     118241327711562        cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0xa0    0x99    0x99    0xe9    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa0000000, 0x3fe99999, 0x0, 0x0}, v2_double = {0x3fe99999a0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xa0, 0x99, 0x99, 0xe9, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xa000, 0x9999, 0x3fe9, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa0000000, 0x3fe99999, 0x0, 0x0}, v2_int64 = {0x3fe99999a0000000, 0x0}, uint128 = 0x3fe99999a0000000}
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It copies a double, 8 bytes, from `xmm0` into the memory at `[rsp+32]`: 0.8000000119.
- **Registers:**  `rip` was `0x7ff6276514ba` and is now `0x7ff6276514c0`. The instruction is 6 bytes long (`f2 0f 11 44 24 20`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00 00 00 00 00` and are now `00 00 00 a0 99 99 e9 3f`. The lowest byte stands first. As a number that is `0x3fe99999a0000000`.

#### Step 22 of 99, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6276514c0 <main.main_Next+100>:    call   0x7ff627769bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c5     <main.main_Next+105>
  rbx 0x7ff62776b01f     140695200772127      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xa3b2, 0x6e6a, 0xc7e6, 0x3f3b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa3b2, 0x6e6a, 0xc7e6, 0x3f3b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x6e6aa3b2, 0x3f3bc7e6, 0x0, 0x0}, v2_double = {0x3f3bc7e66e6aa3b2, 0x0}, v16_int8 = {0xb2, 0xa3, 0x6a, 0x6e, 0xe6, 0xc7, 0x3b, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa3b2, 0x6e6a, 0xc7e6, 0x3f3b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x6e6aa3b2, 0x3f3bc7e6, 0x0, 0x0}, v2_int64 = {0x3f3bc7e66e6aa3b2, 0x0}, uint128 = 0x3f3bc7e66e6aa3b2}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfaed, 0xbacc, 0xc7dc, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfaed, 0xbacc, 0xc7dc, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbaccfaed, 0xbf3bc7dc, 0x0, 0x0}, v2_double = {0xbf3bc7dcbaccfaed, 0x0}, v16_int8 = {0xed, 0xfa, 0xcc, 0xba, 0xdc, 0xc7, 0x3b, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xfaed, 0xbacc, 0xc7dc, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbaccfaed, 0xbf3bc7dc, 0x0, 0x0}, v2_int64 = {0xbf3bc7dcbaccfaed, 0x0}, uint128 = 0xbf3bc7dcbaccfaed}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x46d7, 0xdbb, 0x333, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x46d7, 0xdbb, 0x333, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xdbb46d7, 0x3fd00333, 0x0, 0x0}, v2_double = {0x3fd003330dbb46d7, 0x0}, v16_int8 = {0xd7, 0x46, 0xbb, 0xd, 0x33, 0x3, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x46d7, 0xdbb, 0x333, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xdbb46d7, 0x3fd00333, 0x0, 0x0}, v2_int64 = {0x3fd003330dbb46d7, 0x0}, uint128 = 0x3fd003330dbb46d7}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xc628, 0x7673, 0xdf94, 0x3d6f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc628, 0x7673, 0xdf94, 0x3d6f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x7673c628, 0x3d6fdf94, 0x0, 0x0}, v2_double = {0x3d6fdf947673c628, 0x0}, v16_int8 = {0x28, 0xc6, 0x73, 0x76, 0x94, 0xdf, 0x6f, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc628, 0x7673, 0xdf94, 0x3d6f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x7673c628, 0x3d6fdf94, 0x0, 0x0}, v2_int64 = {0x3d6fdf947673c628, 0x0}, uint128 = 0x3d6fdf947673c628}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x9f7e, 0xec52, 0xc7e8, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9f7e, 0xec52, 0xc7e8, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xec529f7e, 0xbf3bc7e8, 0x0, 0x0}, v2_double = {0xbf3bc7e8ec529f7e, 0x0}, v16_int8 = {0x7e, 0x9f, 0x52, 0xec, 0xe8, 0xc7, 0x3b, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9f7e, 0xec52, 0xc7e8, 0xbf3b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xec529f7e, 0xbf3bc7e8, 0x0, 0x0}, v2_int64 = {0xbf3bc7e8ec529f7e, 0x0}, uint128 = 0xbf3bc7e8ec529f7e}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6279e35d0` and is now `0x20`. `rcx` was `0x7ff62776b000` and is now `0x5ffda0`. `rdx` was `0x403e000000000000` and is now `0x10000`. `r8` was `0x4044000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x3fe3333340000000` and is now `0x2042`. `r10` was `0x6b8a3456054a` and is now `0x5ff870`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff6276514c0` and is now `0x7ff6276514c5`. The instruction is 5 bytes long (`e8 0b 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 99, line 82: `add rbx, 8`

*go to the next arrow*

```text
(gdb) x/i $rip
=> 0x7ff6276514c5 <main.main_Next+105>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c9     <main.main_Next+109>
* rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rbx` held `0x7ff62776b01f`. The processor calculates 0x7ff62776b01f + 8 = 0x7ff62776b027 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff62776b01f` and is now `0x7ff62776b027`. `rip` was `0x7ff6276514c5` and is now `0x7ff6276514c9`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 99, line 83: `lea rax, [Ways_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6276514c9 <main.main_Next+109>:    lea    rax,[rip+0x119b6f]        # 0x7ff62776b03f <Ways_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d0     <main.main_Next+116>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b03f` goes into `rax`. This is the address of `Ways+32`.
- **Registers:**  `rax` was `0x20` and is now `0x7ff62776b03f`. `rip` was `0x7ff6276514c9` and is now `0x7ff6276514d0`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 99, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6276514d0 <main.main_Next+116>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d3     <main.main_Next+119>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff62776b027`, with `rax`, which holds `0x7ff62776b03f`. Secretly it subtracts: 0x7ff62776b027 − 0x7ff62776b03f = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6276514d0` and is now `0x7ff6276514d3`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 99, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6276514d3 <main.main_Next+119>:    jb     0x7ff62765145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765145c     <main.main_Next>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6276514d3` and is now `0x7ff62765145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 99, line 63: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765145c <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651460     <main.main_Next+4>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. That is the address: `0x7ff62776b027`. That is the place that we call `Ways+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765145c` and is now `0x7ff627651460`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b027` (`Ways+8`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 28 of 99, line 64: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff627651460 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651465     <main.main_Next+9>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. It calculates `rbx+0x4` and gets `0x7ff62776b02b`. That is the place that we call `Ways+12`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff627651460` and is now `0x7ff627651465`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02b` (`Ways+12`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 29 of 99, line 65: `call Length`

*how long is it?*

```text
(gdb) x/i $rip
=> 0x7ff627651465 <main.main_Next+9>:    call   0x7ff6276544b0 <Length>
(gdb) nexti
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146a     <main.main_Next+14>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It calls a function that we did not write: `Length`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff627651465` and is now `0x7ff62765146a`. The instruction is 5 bytes long (`e8 46 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 99, line 66: `movss xmm1, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765146a <main.main_Next+14>:    movss  xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146e     <main.main_Next+18>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. That is the address: `0x7ff62776b027`. That is the place that we call `Ways+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm1`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765146a` and is now `0x7ff62765146e`. The instruction is 4 bytes long (`f3 0f 10 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b027` (`Ways+8`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 31 of 99, line 67: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765146e <main.main_Next+18>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651472     <main.main_Next+22>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** It calculates with the lowest float of each register: 5 : 5 = 1. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765146e` and is now `0x7ff627651472`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 99, line 68: `movss [Short_X], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651472 <main.main_Next+22>:    movss  DWORD PTR [rip+0x16ebb6],xmm1        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x9a    0x99    0x19    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147a     <main.main_Next+30>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x80    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_X]`. The number is 1.
- **Registers:**  `rip` was `0x7ff627651472` and is now `0x7ff62765147a`. The instruction is 8 bytes long (`f3 0f 11 0d b6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0030` were `9a 99 19 3f` and are now `00 00 80 3f`. The lowest byte stands first. As a float that is 1.

#### Step 33 of 99, line 69: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff62765147a <main.main_Next+30>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147f     <main.main_Next+35>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. It calculates `rbx+0x4` and gets `0x7ff62776b02b`. That is the place that we call `Ways+12`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765147a` and is now `0x7ff62765147f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02b` (`Ways+12`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 34 of 99, line 70: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765147f <main.main_Next+35>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651483     <main.main_Next+39>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 0 : 5 = 0. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765147f` and is now `0x7ff627651483`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 99, line 71: `movss [Short_Y], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651483 <main.main_Next+39>:    movss  DWORD PTR [rip+0x16eba9],xmm1        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765148b     <main.main_Next+47>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_Y]`. The number is 0.
- **Registers:**  `rip` was `0x7ff627651483` and is now `0x7ff62765148b`. The instruction is 8 bytes long (`f3 0f 11 0d a9 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0034` were `cd cc 4c 3f` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 36 of 99, line 72: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff62765148b <main.main_Next+47>:    lea    rcx,[rip+0x119b6e]        # 0x7ff62776b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651492     <main.main_Next+54>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff62776b000`. `rip` was `0x7ff62765148b` and is now `0x7ff627651492`. The instruction is 7 bytes long (`48 8d 0d 6e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 99, line 73: `cvtss2sd xmm1, [rbx]`

*X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff627651492 <main.main_Next+54>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651496     <main.main_Next+58>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b027
0x7ff62776b027 <Ways+8>:    0x00    0x00    0xa0    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40140000, 0x0, 0x0}, v2_double = {0x4014000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x14, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40140000, 0x0, 0x0}, v2_int64 = {0x4014000000000000, 0x0}, uint128 = 0x4014000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. That is the address: `0x7ff62776b027`. That is the place that we call `Ways+8`. It makes a double (8 bytes) from the float 5. The result is 5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff627651492` and is now `0x7ff627651496`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b027` (`Ways+8`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 38 of 99, line 74: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff627651496 <main.main_Next+58>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765149b     <main.main_Next+63>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40140000, 0x0, 0x0}, v2_double = {0x4014000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x14, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4014, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40140000, 0x0, 0x0}, v2_int64 = {0x4014000000000000, 0x0}, uint128 = 0x4014000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4014000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4014000000000000`. `rip` was `0x7ff627651496` and is now `0x7ff62765149b`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 99, line 75: `cvtss2sd xmm2, [rbx+4]`

*Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff62765149b <main.main_Next+63>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514a0     <main.main_Next+68>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02b
0x7ff62776b02b <Ways+12>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b027`. It calculates `rbx+0x4` and gets `0x7ff62776b02b`. That is the place that we call `Ways+12`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff62765149b` and is now `0x7ff6276514a0`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02b` (`Ways+12`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 40 of 99, line 76: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514a0 <main.main_Next+68>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159      * r8  0x0                0                    * rip    0x7ff6276514a5     <main.main_Next+73>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff6276514a0` and is now `0x7ff6276514a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 99, line 77: `cvtss2sd xmm3, [Short_X]`

*the new X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514a5 <main.main_Next+73>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb83]        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x0                0                    * rip    0x7ff6276514ad     <main.main_Next+81>
  rbx 0x7ff62776b027     140695200772135        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x80    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ff00000, 0x0, 0x0}, v2_double = {0x3ff0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ff00000, 0x0, 0x0}, v2_int64 = {0x3ff0000000000000, 0x0}, uint128 = 0x3ff0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It makes a double (8 bytes) from the float 1. The result is 1. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514a5` and is now `0x7ff6276514ad`. The instruction is 8 bytes long (`f3 0f 5a 1d 83 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0030`: `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 42 of 99, line 78: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514ad <main.main_Next+81>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x0                0                    * rip    0x7ff6276514b2     <main.main_Next+86>
  rbx 0x7ff62776b027     140695200772135      * r9  0x3ff0000000000000 4607182418800017408    eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ff00000, 0x0, 0x0}, v2_double = {0x3ff0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ff00000, 0x0, 0x0}, v2_int64 = {0x3ff0000000000000, 0x0}, uint128 = 0x3ff0000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3ff0000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x3ff0000000000000`. `rip` was `0x7ff6276514ad` and is now `0x7ff6276514b2`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 99, line 79: `cvtss2sd xmm0, [Short_Y]`

*the new Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514b2 <main.main_Next+86>:    cvtss2sd xmm0,DWORD PTR [rip+0x16eb7a]        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x0                0                    * rip    0x7ff6276514ba     <main.main_Next+94>
  rbx 0x7ff62776b027     140695200772135        r9  0x3ff0000000000000 4607182418800017408    eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x3fe99999a0000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514b2` and is now `0x7ff6276514ba`. The instruction is 8 bytes long (`f3 0f 5a 05 7a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0034`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 44 of 99, line 80: `movsd [rsp+32], xmm0`

*it is place 5*

```text
(gdb) x/i $rip
=> 0x7ff6276514ba <main.main_Next+94>:    movsd  QWORD PTR [rsp+0x20],xmm0
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0xa0    0x99    0x99    0xe9    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x0                0                    * rip    0x7ff6276514c0     <main.main_Next+100>
  rbx 0x7ff62776b027     140695200772135        r9  0x3ff0000000000000 4607182418800017408    eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x4014000000000000 4617315517961601024    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x403e000000000000
0x5ffe60:    0x4044000000000000    0x3fe3333340000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It copies a double, 8 bytes, from `xmm0` into the memory at `[rsp+32]`: 0.
- **Registers:**  `rip` was `0x7ff6276514ba` and is now `0x7ff6276514c0`. The instruction is 6 bytes long (`f2 0f 11 44 24 20`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `00 00 00 a0 99 99 e9 3f` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 45 of 99, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6276514c0 <main.main_Next+100>:    call   0x7ff627769bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c5     <main.main_Next+105>
  rbx 0x7ff62776b027     140695200772135      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff62776b03f` and is now `0x20`. `rcx` was `0x7ff62776b000` and is now `0x5ffda0`. `rdx` was `0x4014000000000000` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x3ff0000000000000` and is now `0x2042`. `rip` was `0x7ff6276514c0` and is now `0x7ff6276514c5`. The instruction is 5 bytes long (`e8 0b 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 99, line 82: `add rbx, 8`

*go to the next arrow*

```text
(gdb) x/i $rip
=> 0x7ff6276514c5 <main.main_Next+105>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c9     <main.main_Next+109>
* rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rbx` held `0x7ff62776b027`. The processor calculates 0x7ff62776b027 + 8 = 0x7ff62776b02f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff62776b027` and is now `0x7ff62776b02f`. `rip` was `0x7ff6276514c5` and is now `0x7ff6276514c9`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 99, line 83: `lea rax, [Ways_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6276514c9 <main.main_Next+109>:    lea    rax,[rip+0x119b6f]        # 0x7ff62776b03f <Ways_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d0     <main.main_Next+116>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b03f` goes into `rax`. This is the address of `Ways+32`.
- **Registers:**  `rax` was `0x20` and is now `0x7ff62776b03f`. `rip` was `0x7ff6276514c9` and is now `0x7ff6276514d0`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 99, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6276514d0 <main.main_Next+116>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d3     <main.main_Next+119>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff62776b02f`, with `rax`, which holds `0x7ff62776b03f`. Secretly it subtracts: 0x7ff62776b02f − 0x7ff62776b03f = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6276514d0` and is now `0x7ff6276514d3`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 99, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6276514d3 <main.main_Next+119>:    jb     0x7ff62765145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765145c     <main.main_Next>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6276514d3` and is now `0x7ff62765145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 99, line 63: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765145c <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651460     <main.main_Next+4>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x0, 0x0, 0x0}, v2_double = {0xc0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc0000000, 0x0}, uint128 = 0xc0000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. That is the address: `0x7ff62776b02f`. That is the place that we call `Ways+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is -2. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765145c` and is now `0x7ff627651460`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02f` (`Ways+16`): `00 00 00 c0`. The lowest byte stands first. Reading does not change them. As a float that is -2.

#### Step 51 of 99, line 64: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff627651460 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651465     <main.main_Next+9>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. It calculates `rbx+0x4` and gets `0x7ff62776b033`. That is the place that we call `Ways+20`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 2. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff627651460` and is now `0x7ff627651465`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b033` (`Ways+20`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 52 of 99, line 65: `call Length`

*how long is it?*

```text
(gdb) x/i $rip
=> 0x7ff627651465 <main.main_Next+9>:    call   0x7ff6276544b0 <Length>
(gdb) nexti
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146a     <main.main_Next+14>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x403504f3, 0x0, 0x0, 0x0}, v2_double = {0x403504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x403504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x403504f3, 0x0}, uint128 = 0x403504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40800000, 0x0, 0x0, 0x0}, v2_double = {0x40800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40800000, 0x0, 0x0, 0x0}, v2_int64 = {0x40800000, 0x0}, uint128 = 0x40800000}
```

- **What:** It calls a function that we did not write: `Length`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 2.828427. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff627651465` and is now `0x7ff62765146a`. The instruction is 5 bytes long (`e8 46 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 99, line 66: `movss xmm1, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765146a <main.main_Next+14>:    movss  xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146e     <main.main_Next+18>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x0, 0x0, 0x0}, v2_double = {0xc0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc0000000, 0x0}, uint128 = 0xc0000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. That is the address: `0x7ff62776b02f`. That is the place that we call `Ways+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm1`. The number is -2. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765146a` and is now `0x7ff62765146e`. The instruction is 4 bytes long (`f3 0f 10 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02f` (`Ways+16`): `00 00 00 c0`. The lowest byte stands first. Reading does not change them. As a float that is -2.

#### Step 54 of 99, line 67: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765146e <main.main_Next+18>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651472     <main.main_Next+22>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x403504f3, 0x0, 0x0, 0x0}, v2_double = {0x403504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x403504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x403504f3, 0x0}, uint128 = 0x403504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
```

- **What:** It calculates with the lowest float of each register: -2 : 2.828427 = -0.7071068. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765146e` and is now `0x7ff627651472`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 99, line 68: `movss [Short_X], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651472 <main.main_Next+22>:    movss  DWORD PTR [rip+0x16ebb6],xmm1        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147a     <main.main_Next+30>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0xf3    0x04    0x35    0xbf
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_X]`. The number is -0.7071068.
- **Registers:**  `rip` was `0x7ff627651472` and is now `0x7ff62765147a`. The instruction is 8 bytes long (`f3 0f 11 0d b6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0030` were `00 00 80 3f` and are now `f3 04 35 bf`. The lowest byte stands first. As a float that is -0.7071068.

#### Step 56 of 99, line 69: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff62765147a <main.main_Next+30>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147f     <main.main_Next+35>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. It calculates `rbx+0x4` and gets `0x7ff62776b033`. That is the place that we call `Ways+20`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 2. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765147a` and is now `0x7ff62765147f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b033` (`Ways+20`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 57 of 99, line 70: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765147f <main.main_Next+35>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651483     <main.main_Next+39>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x403504f3, 0x0, 0x0, 0x0}, v2_double = {0x403504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x4035, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x403504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x403504f3, 0x0}, uint128 = 0x403504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** It calculates with the lowest float of each register: 2 : 2.828427 = 0.7071068. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765147f` and is now `0x7ff627651483`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 99, line 71: `movss [Short_Y], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651483 <main.main_Next+39>:    movss  DWORD PTR [rip+0x16eba9],xmm1        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765148b     <main.main_Next+47>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xf3    0x04    0x35    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_Y]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x7ff627651483` and is now `0x7ff62765148b`. The instruction is 8 bytes long (`f3 0f 11 0d a9 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0034` were `00 00 00 00` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 59 of 99, line 72: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff62765148b <main.main_Next+47>:    lea    rcx,[rip+0x119b6e]        # 0x7ff62776b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651492     <main.main_Next+54>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff62776b000`. `rip` was `0x7ff62765148b` and is now `0x7ff627651492`. The instruction is 7 bytes long (`48 8d 0d 6e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 99, line 73: `cvtss2sd xmm1, [rbx]`

*X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff627651492 <main.main_Next+54>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651496     <main.main_Next+58>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b02f
0x7ff62776b02f <Ways+16>:    0x00    0x00    0x00    0xc0
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc0000000, 0x0, 0x0}, v2_double = {0xc000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc0000000, 0x0, 0x0}, v2_int64 = {0xc000000000000000, 0x0}, uint128 = 0xc000000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. That is the address: `0x7ff62776b02f`. That is the place that we call `Ways+16`. It makes a double (8 bytes) from the float -2. The result is -2. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff627651492` and is now `0x7ff627651496`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b02f` (`Ways+16`): `00 00 00 c0`. The lowest byte stands first. Reading does not change them. As a float that is -2.

#### Step 61 of 99, line 74: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff627651496 <main.main_Next+58>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765149b     <main.main_Next+63>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc0000000, 0x0, 0x0}, v2_double = {0xc000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xc000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc0000000, 0x0, 0x0}, v2_int64 = {0xc000000000000000, 0x0}, uint128 = 0xc000000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0xc000000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0xc000000000000000`. `rip` was `0x7ff627651496` and is now `0x7ff62765149b`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 99, line 75: `cvtss2sd xmm2, [rbx+4]`

*Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff62765149b <main.main_Next+63>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514a0     <main.main_Next+68>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b033
0x7ff62776b033 <Ways+20>:    0x00    0x00    0x00    0x40
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40000000, 0x0, 0x0}, v2_double = {0x4000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40000000, 0x0, 0x0}, v2_int64 = {0x4000000000000000, 0x0}, uint128 = 0x4000000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b02f`. It calculates `rbx+0x4` and gets `0x7ff62776b033`. That is the place that we call `Ways+20`. It makes a double (8 bytes) from the float 2. The result is 2. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff62765149b` and is now `0x7ff6276514a0`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b033` (`Ways+20`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 63 of 99, line 76: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514a0 <main.main_Next+68>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159      * r8  0x4000000000000000 4611686018427387904  * rip    0x7ff6276514a5     <main.main_Next+73>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40000000, 0x0, 0x0}, v2_double = {0x4000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40000000, 0x0, 0x0}, v2_int64 = {0x4000000000000000, 0x0}, uint128 = 0x4000000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4000000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4000000000000000`. `rip` was `0x7ff6276514a0` and is now `0x7ff6276514a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 99, line 77: `cvtss2sd xmm3, [Short_X]`

*the new X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514a5 <main.main_Next+73>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb83]        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff6276514ad     <main.main_Next+81>
  rbx 0x7ff62776b02f     140695200772143        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0xf3    0x04    0x35    0xbf
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_double = {0xbfe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_int64 = {0xbfe6a09e60000000, 0x0}, uint128 = 0xbfe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It makes a double (8 bytes) from the float -0.7071068. The result is -0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514a5` and is now `0x7ff6276514ad`. The instruction is 8 bytes long (`f3 0f 5a 1d 83 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0030`: `f3 04 35 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.7071068.

#### Step 65 of 99, line 78: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514ad <main.main_Next+81>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff6276514b2     <main.main_Next+86>
  rbx 0x7ff62776b02f     140695200772143      * r9  0xbfe6a09e60000000 -4618827765745975296   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_double = {0xbfe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_int64 = {0xbfe6a09e60000000, 0x0}, uint128 = 0xbfe6a09e60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0xbfe6a09e60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0xbfe6a09e60000000`. `rip` was `0x7ff6276514ad` and is now `0x7ff6276514b2`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 99, line 79: `cvtss2sd xmm0, [Short_Y]`

*the new Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514b2 <main.main_Next+86>:    cvtss2sd xmm0,DWORD PTR [rip+0x16eb7a]        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff6276514ba     <main.main_Next+94>
  rbx 0x7ff62776b02f     140695200772143        r9  0xbfe6a09e60000000 -4618827765745975296   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x0000000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xf3    0x04    0x35    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514b2` and is now `0x7ff6276514ba`. The instruction is 8 bytes long (`f3 0f 5a 05 7a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0034`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 67 of 99, line 80: `movsd [rsp+32], xmm0`

*it is place 5*

```text
(gdb) x/i $rip
=> 0x7ff6276514ba <main.main_Next+94>:    movsd  QWORD PTR [rsp+0x20],xmm0
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x4000000000000000 4611686018427387904  * rip    0x7ff6276514c0     <main.main_Next+100>
  rbx 0x7ff62776b02f     140695200772143        r9  0xbfe6a09e60000000 -4618827765745975296   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0xc000000000000000 -4611686018427387904   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x4014000000000000
0x5ffe60:    0x0000000000000000    0x3ff0000000000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x60    0x9e    0xa0    0xe6    0x3f
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It copies a double, 8 bytes, from `xmm0` into the memory at `[rsp+32]`: 0.7071067691.
- **Registers:**  `rip` was `0x7ff6276514ba` and is now `0x7ff6276514c0`. The instruction is 6 bytes long (`f2 0f 11 44 24 20`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `00 00 00 00 00 00 00 00` and are now `00 00 00 60 9e a0 e6 3f`. The lowest byte stands first. As a number that is `0x3fe6a09e60000000`.

#### Step 68 of 99, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6276514c0 <main.main_Next+100>:    call   0x7ff627769bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c5     <main.main_Next+105>
  rbx 0x7ff62776b02f     140695200772143      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_double = {0xbf0851b694e64b94, 0x0}, v16_int8 = {0x94, 0x4b, 0xe6, 0x94, 0xb6, 0x51, 0x8, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_int64 = {0xbf0851b694e64b94, 0x0}, uint128 = 0xbf0851b694e64b94}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_double = {0x3f0851f6a63d40e8, 0x0}, v16_int8 = {0xe8, 0x40, 0x3d, 0xa6, 0xf6, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_int64 = {0x3f0851f6a63d40e8, 0x0}, uint128 = 0x3f0851f6a63d40e8}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_double = {0x3fcfff4cd0e22222, 0x0}, v16_int8 = {0x22, 0x22, 0xe2, 0xd0, 0x4c, 0xff, 0xcf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_int64 = {0x3fcfff4cd0e22222, 0x0}, uint128 = 0x3fcfff4cd0e22222}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_double = {0x3ca2c20000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc2, 0xa2, 0x3c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_int64 = {0x3ca2c20000000000, 0x0}, uint128 = 0x3ca2c20000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_double = {0x3f0851a2a5a66d32, 0x0}, v16_int8 = {0x32, 0x6d, 0xa6, 0xa5, 0xa2, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_int64 = {0x3f0851a2a5a66d32, 0x0}, uint128 = 0x3f0851a2a5a66d32}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff62776b03f` and is now `0x20`. `rcx` was `0x7ff62776b000` and is now `0x5ffda0`. `rdx` was `0xc000000000000000` and is now `0x10000`. `r8` was `0x4000000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0xbfe6a09e60000000` and is now `0x2042`. `rip` was `0x7ff6276514c0` and is now `0x7ff6276514c5`. The instruction is 5 bytes long (`e8 0b 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 99, line 82: `add rbx, 8`

*go to the next arrow*

```text
(gdb) x/i $rip
=> 0x7ff6276514c5 <main.main_Next+105>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c9     <main.main_Next+109>
* rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rbx` held `0x7ff62776b02f`. The processor calculates 0x7ff62776b02f + 8 = 0x7ff62776b037 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff62776b02f` and is now `0x7ff62776b037`. `rip` was `0x7ff6276514c5` and is now `0x7ff6276514c9`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 99, line 83: `lea rax, [Ways_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6276514c9 <main.main_Next+109>:    lea    rax,[rip+0x119b6f]        # 0x7ff62776b03f <Ways_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d0     <main.main_Next+116>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b03f` goes into `rax`. This is the address of `Ways+32`.
- **Registers:**  `rax` was `0x20` and is now `0x7ff62776b03f`. `rip` was `0x7ff6276514c9` and is now `0x7ff6276514d0`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 99, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6276514d0 <main.main_Next+116>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d3     <main.main_Next+119>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff62776b037`, with `rax`, which holds `0x7ff62776b03f`. Secretly it subtracts: 0x7ff62776b037 − 0x7ff62776b03f = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6276514d0` and is now `0x7ff6276514d3`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 99, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6276514d3 <main.main_Next+119>:    jb     0x7ff62765145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765145c     <main.main_Next>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6276514d3` and is now `0x7ff62765145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 99, line 63: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765145c <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651460     <main.main_Next+4>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. That is the address: `0x7ff62776b037`. That is the place that we call `Ways+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765145c` and is now `0x7ff627651460`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b037` (`Ways+24`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 74 of 99, line 64: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff627651460 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651465     <main.main_Next+9>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4610000, 0x0, 0x0, 0x0}, v2_double = {0xc4610000, 0x0}, v16_int8 = {0x0, 0x0, 0x61, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4610000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4610000, 0x0}, uint128 = 0xc4610000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. It calculates `rbx+0x4` and gets `0x7ff62776b03b`. That is the place that we call `Ways+28`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is -900. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff627651460` and is now `0x7ff627651465`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b03b` (`Ways+28`): `00 00 61 c4`. The lowest byte stands first. Reading does not change them. As a float that is -900.

#### Step 75 of 99, line 65: `call Length`

*how long is it?*

```text
(gdb) x/i $rip
=> 0x7ff627651465 <main.main_Next+9>:    call   0x7ff6276544b0 <Length>
(gdb) nexti
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146a     <main.main_Next+14>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44610000, 0x0, 0x0, 0x0}, v2_double = {0x44610000, 0x0}, v16_int8 = {0x0, 0x0, 0x61, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44610000, 0x0, 0x0, 0x0}, v2_int64 = {0x44610000, 0x0}, uint128 = 0x44610000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc100, 0x4945, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc100, 0x4945, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4945c100, 0x0, 0x0, 0x0}, v2_double = {0x4945c100, 0x0}, v16_int8 = {0x0, 0xc1, 0x45, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0xc100, 0x4945, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4945c100, 0x0, 0x0, 0x0}, v2_int64 = {0x4945c100, 0x0}, uint128 = 0x4945c100}
```

- **What:** It calls a function that we did not write: `Length`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 900. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff627651465` and is now `0x7ff62765146a`. The instruction is 5 bytes long (`e8 46 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 99, line 66: `movss xmm1, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff62765146a <main.main_Next+14>:    movss  xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765146e     <main.main_Next+18>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. That is the address: `0x7ff62776b037`. That is the place that we call `Ways+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765146a` and is now `0x7ff62765146e`. The instruction is 4 bytes long (`f3 0f 10 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b037` (`Ways+24`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 77 of 99, line 67: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765146e <main.main_Next+18>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651472     <main.main_Next+22>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44610000, 0x0, 0x0, 0x0}, v2_double = {0x44610000, 0x0}, v16_int8 = {0x0, 0x0, 0x61, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44610000, 0x0, 0x0, 0x0}, v2_int64 = {0x44610000, 0x0}, uint128 = 0x44610000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 0 : 900 = 0. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765146e` and is now `0x7ff627651472`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 99, line 68: `movss [Short_X], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651472 <main.main_Next+22>:    movss  DWORD PTR [rip+0x16ebb6],xmm1        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147a     <main.main_Next+30>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_X]`. The number is 0.
- **Registers:**  `rip` was `0x7ff627651472` and is now `0x7ff62765147a`. The instruction is 8 bytes long (`f3 0f 11 0d b6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0030` were `f3 04 35 bf` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 79 of 99, line 69: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff62765147a <main.main_Next+30>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765147f     <main.main_Next+35>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4610000, 0x0, 0x0, 0x0}, v2_double = {0xc4610000, 0x0}, v16_int8 = {0x0, 0x0, 0x61, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4610000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4610000, 0x0}, uint128 = 0xc4610000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. It calculates `rbx+0x4` and gets `0x7ff62776b03b`. That is the place that we call `Ways+28`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is -900. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff62765147a` and is now `0x7ff62765147f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b03b` (`Ways+28`): `00 00 61 c4`. The lowest byte stands first. Reading does not change them. As a float that is -900.

#### Step 80 of 99, line 70: `divss xmm1, xmm0`

*divide it by the length*

```text
(gdb) x/i $rip
=> 0x7ff62765147f <main.main_Next+35>:    divss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651483     <main.main_Next+39>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44610000, 0x0, 0x0, 0x0}, v2_double = {0x44610000, 0x0}, v16_int8 = {0x0, 0x0, 0x61, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4461, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44610000, 0x0, 0x0, 0x0}, v2_int64 = {0x44610000, 0x0}, uint128 = 0x44610000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
```

- **What:** It calculates with the lowest float of each register: -900 : 900 = -1. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff62765147f` and is now `0x7ff627651483`. The instruction is 4 bytes long (`f3 0f 5e c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 99, line 71: `movss [Short_Y], xmm1`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff627651483 <main.main_Next+39>:    movss  DWORD PTR [rip+0x16eba9],xmm1        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765148b     <main.main_Next+47>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x80    0xbf
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Short_Y]`. The number is -1.
- **Registers:**  `rip` was `0x7ff627651483` and is now `0x7ff62765148b`. The instruction is 8 bytes long (`f3 0f 11 0d a9 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6277c0034` were `f3 04 35 3f` and are now `00 00 80 bf`. The lowest byte stands first. As a float that is -1.

#### Step 82 of 99, line 72: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff62765148b <main.main_Next+47>:    lea    rcx,[rip+0x119b6e]        # 0x7ff62776b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651492     <main.main_Next+54>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff62776b000`. `rip` was `0x7ff62765148b` and is now `0x7ff627651492`. The instruction is 7 bytes long (`48 8d 0d 6e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 99, line 73: `cvtss2sd xmm1, [rbx]`

*X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff627651492 <main.main_Next+54>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff627651496     <main.main_Next+58>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b037
0x7ff62776b037 <Ways+24>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. That is the address: `0x7ff62776b037`. That is the place that we call `Ways+24`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff627651492` and is now `0x7ff627651496`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b037` (`Ways+24`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 84 of 99, line 74: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff627651496 <main.main_Next+58>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff62765149b     <main.main_Next+63>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff627651496` and is now `0x7ff62765149b`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 99, line 75: `cvtss2sd xmm2, [rbx+4]`

*Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff62765149b <main.main_Next+63>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514a0     <main.main_Next+68>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff62776b03b
0x7ff62776b03b <Ways+28>:    0x00    0x00    0x61    0xc4
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc08c2000, 0x0, 0x0}, v2_double = {0xc08c200000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x8c, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc08c2000, 0x0, 0x0}, v2_int64 = {0xc08c200000000000, 0x0}, uint128 = 0xc08c200000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62776b037`. It calculates `rbx+0x4` and gets `0x7ff62776b03b`. That is the place that we call `Ways+28`. It makes a double (8 bytes) from the float -900. The result is -900. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff62765149b` and is now `0x7ff6276514a0`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62776b03b` (`Ways+28`): `00 00 61 c4`. The lowest byte stands first. Reading does not change them. As a float that is -900.

#### Step 86 of 99, line 76: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514a0 <main.main_Next+68>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159      * r8  0xc08c200000000000 -4572244337315807232 * rip    0x7ff6276514a5     <main.main_Next+73>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc08c2000, 0x0, 0x0}, v2_double = {0xc08c200000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x8c, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x2000, 0xc08c, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc08c2000, 0x0, 0x0}, v2_int64 = {0xc08c200000000000, 0x0}, uint128 = 0xc08c200000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0xc08c200000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc08c200000000000`. `rip` was `0x7ff6276514a0` and is now `0x7ff6276514a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 99, line 77: `cvtss2sd xmm3, [Short_X]`

*the new X with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514a5 <main.main_Next+73>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb83]        # 0x7ff6277c0030 <Short_X>
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0xc08c200000000000 -4572244337315807232 * rip    0x7ff6276514ad     <main.main_Next+81>
  rbx 0x7ff62776b037     140695200772151        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0030
0x7ff6277c0030 <Short_X>:    0x00    0x00    0x00    0x00
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0030`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514a5` and is now `0x7ff6276514ad`. The instruction is 8 bytes long (`f3 0f 5a 1d 83 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 88 of 99, line 78: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6276514ad <main.main_Next+81>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0xc08c200000000000 -4572244337315807232 * rip    0x7ff6276514b2     <main.main_Next+86>
  rbx 0x7ff62776b037     140695200772151      * r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff6276514ad` and is now `0x7ff6276514b2`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 99, line 79: `cvtss2sd xmm0, [Short_Y]`

*the new Y with 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6276514b2 <main.main_Next+86>:    cvtss2sd xmm0,DWORD PTR [rip+0x16eb7a]        # 0x7ff6277c0034 <Short_Y>
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x80    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0xc08c200000000000 -4572244337315807232 * rip    0x7ff6276514ba     <main.main_Next+94>
  rbx 0x7ff62776b037     140695200772151        r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0x3fe6a09e60000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/4xb 0x7ff6277c0034
0x7ff6277c0034 <Short_Y>:    0x00    0x00    0x80    0xbf
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xbff00000, 0x0, 0x0}, v2_double = {0xbff0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xbff00000, 0x0, 0x0}, v2_int64 = {0xbff0000000000000, 0x0}, uint128 = 0xbff0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6277c0034`. It makes a double (8 bytes) from the float -1. The result is -1. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6276514b2` and is now `0x7ff6276514ba`. The instruction is 8 bytes long (`f3 0f 5a 05 7a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6277c0034`: `00 00 80 bf`. The lowest byte stands first. Reading does not change them. As a float that is -1.

#### Step 90 of 99, line 80: `movsd [rsp+32], xmm0`

*it is place 5*

```text
(gdb) x/i $rip
=> 0x7ff6276514ba <main.main_Next+94>:    movsd  QWORD PTR [rsp+0x20],xmm0
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x60    0x9e    0xa0    0xe6    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0xc08c200000000000 -4572244337315807232 * rip    0x7ff6276514c0     <main.main_Next+100>
  rbx 0x7ff62776b037     140695200772151        r9  0x0                0                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff62776b000     140695200772096        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0xc000000000000000
0x5ffe60:    0x4000000000000000    0xbfe6a09e60000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x00    0x00    0x00    0x00    0x00    0x00    0xf0    0xbf
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xbff00000, 0x0, 0x0}, v2_double = {0xbff0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xbff00000, 0x0, 0x0}, v2_int64 = {0xbff0000000000000, 0x0}, uint128 = 0xbff0000000000000}
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It copies a double, 8 bytes, from `xmm0` into the memory at `[rsp+32]`: -1.
- **Registers:**  `rip` was `0x7ff6276514ba` and is now `0x7ff6276514c0`. The instruction is 6 bytes long (`f2 0f 11 44 24 20`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `00 00 00 60 9e a0 e6 3f` and are now `00 00 00 00 00 00 f0 bf`. The lowest byte stands first. As a number that is `0xbff0000000000000`.

#### Step 91 of 99, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6276514c0 <main.main_Next+100>:    call   0x7ff627769bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c5     <main.main_Next+105>
  rbx 0x7ff62776b037     140695200772151      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff871           6289521                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff62776b03f` and is now `0x20`. `rcx` was `0x7ff62776b000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0xc08c200000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5ff870` and is now `0x5ff871`. `rip` was `0x7ff6276514c0` and is now `0x7ff6276514c5`. The instruction is 5 bytes long (`e8 0b 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 99, line 82: `add rbx, 8`

*go to the next arrow*

```text
(gdb) x/i $rip
=> 0x7ff6276514c5 <main.main_Next+105>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514c9     <main.main_Next+109>
* rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rbx` held `0x7ff62776b037`. The processor calculates 0x7ff62776b037 + 8 = 0x7ff62776b03f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff62776b037` and is now `0x7ff62776b03f`. `rip` was `0x7ff6276514c5` and is now `0x7ff6276514c9`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 99, line 83: `lea rax, [Ways_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6276514c9 <main.main_Next+109>:    lea    rax,[rip+0x119b6f]        # 0x7ff62776b03f <Ways_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d0     <main.main_Next+116>
  rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62776b03f` goes into `rax`. This is the address of `Ways+32`.
- **Registers:**  `rax` was `0x20` and is now `0x7ff62776b03f`. `rip` was `0x7ff6276514c9` and is now `0x7ff6276514d0`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 99, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6276514d0 <main.main_Next+116>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d3     <main.main_Next+119>
  rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff62776b03f`, with `rax`, which holds `0x7ff62776b03f`. Secretly it subtracts: 0x7ff62776b03f − 0x7ff62776b03f = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6276514d0` and is now `0x7ff6276514d3`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 99, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6276514d3 <main.main_Next+119>:    jb     0x7ff62765145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62776b03f     140695200772159        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d5     <main.main_Pop_Regi…
  rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6276514d3` and is now `0x7ff6276514d5`. The instruction is 2 bytes long (`72 87`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 99, line 87: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6276514d5 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514d7     <main.main_Pop_Regi…
  rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6279e3490    0x0000000000000000
0x5ffe60:    0xc08c200000000000    0x0000000000000000
0x5ffe70:    0xbff0000000000000    0x00007ff6279e3490
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 662089791 (in hex `0x2776b03f`).
- **Registers:**  `rax` was `0x7ff62776b03f` and is now `0x0`. `rip` was `0x7ff6276514d5` and is now `0x7ff6276514d7`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 99, line 88: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6276514d7 <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514db     <main.main_Pop_Regi…
  rbx 0x7ff62776b03f     140695200772159        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6279e3490    0x00007ff6276510c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff627768100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 48 = 6291072 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe80`. `rip` was `0x7ff6276514d7` and is now `0x7ff6276514db`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 98 of 99, line 89: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6276514db <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276514dc     <main.main_Pop_Regi…
* rbx 0x7ff6279e3490     140695203361936        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6276510c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff627768100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6279e3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff62776b03f` and is now `0x7ff6279e3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6276514db` and is now `0x7ff6276514dc`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 9e 27 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 99 of 99, line 90: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6276514dc <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6276510c9     <__tmainCRTStartup+…
  rbx 0x7ff6279e3490     140695203361936        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff871           6289521                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x788a30           7899696                es     0x2b               43
  rbp 0x7ff6279e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7885c0           7898560                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff627768100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/63xb 0x7ff62776b000
0x7ff62776b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x35
0x7ff62776b008 <__data_start__+8>:    0x2e    0x30    0x66    0x20    0x20    0x20    0x2d    0x3e
0x7ff62776b010 <__data_start__+16>:    0x20    0x20    0x25    0x36    0x2e    0x33    0x66    0x20
0x7ff62776b018 <__data_start__+24>:    0x25    0x36    0x2e    0x33    0x66    0x0a    0x00    0x00
0x7ff62776b020 <Ways+1>:    0x00    0xf0    0x41    0x00    0x00    0x20    0x42    0x00
0x7ff62776b028 <Ways+9>:    0x00    0xa0    0x40    0x00    0x00    0x00    0x00    0x00
0x7ff62776b030 <Ways+17>:    0x00    0x00    0xc0    0x00    0x00    0x00    0x40    0x00
0x7ff62776b038 <Ways+25>:    0x00    0x00    0x00    0x00    0x00    0x61    0xc4
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6276510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6276514dc` and is now `0x7ff6276510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 65 27 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `sight.asm`: the source code

```nasm
;
; FILE: sight.asm
;
; DESCRIPTION:
; A guard sees what is in front of it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Dot                                                      ; measures how two arrows agree
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "What does the guard see?", 0                       ; title of the window
Guard_X:
  dd        320.0                                               ; place of the guard, across
Guard_Y:
  dd        200.0                                               ; place of the guard, down
Look_X:
  dd        0.8                                                 ; arrow where it looks, across
Look_Y:
  dd        -0.6                                                ; arrow where it looks, down

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Way_X:
  resd      1                                                   ; way to the point, across
Way_Y:
  resd      1                                                   ; way to the point, down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for 160 points if a guard sees them.
;
; @details The sign of the dot product is the answer.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       r12d, 20                                            ; begin at the top
.main_Row:
  mov       ebx, 20                                             ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm2, ebx                                           ; load X of the point
  subss     xmm2, [Guard_X]                                     ; way from the guard, across
  movss     [Way_X], xmm2                                       ; keep it
  cvtsi2ss  xmm3, r12d                                          ; load Y of the point
  subss     xmm3, [Guard_Y]                                     ; way from the guard, down
  movss     [Way_Y], xmm3                                       ; keep it
  mov       r14d, GRAY                                          ; expect that it is not seen
  movss     xmm0, [Look_X]                                      ; load where it looks, across
  movss     xmm1, [Look_Y]                                      ; load where it looks, down
  call      Dot                                                 ; do both arrows agree?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is the result above 0?
  jbe       .main_Draw                                          ; branch if not
  mov       r14d, GREEN                                         ; it is in front
.main_Draw:
  lea       ecx, [rbx-5]                                        ; its left edge
  lea       edx, [r12-5]                                        ; its top edge
  mov       r8d, 10                                             ; load the width
  mov       r9d, 10                                             ; load the height
  mov       dword [rsp+32], r14d                                ; load the color
  call      DrawRectangle                                       ; draw the point
  add       ebx, 40                                             ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for the whole row
  add       r12d, 40                                            ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
  mov       ecx, 312                                            ; left edge of the guard
  mov       edx, 192                                            ; top edge of the guard
  mov       r8d, 16                                             ; load the width
  mov       r9d, 16                                             ; load the height
  mov       dword [rsp+32], RED                                 ; load the color
  call      DrawRectangle                                       ; draw the guard
  mov       ecx, 320                                            ; load X of the guard
  mov       edx, 200                                            ; load Y of the guard
  mov       r8d, 360                                            ; load X of the end
  mov       r9d, 170                                            ; load Y of the end
  mov       dword [rsp+32], RED                                 ; load the color
  call      DrawLine                                            ; draw where it looks
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                           | **What it does**                                             |
| -------- | ---------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`            | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`              | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Dot`                       | `Dot` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawLine`                  | `DrawLine` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`             | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern Next_Picture`              | `Next_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Open_Screen`               | `Open_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`              | `Show_Picture` is not in this file. The linker finds it in another file. |
| 24       | `global main`                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                           | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "What does the guard see?", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Guard_X:`                         | A name for the memory that follows. In the code, `Guard_X` is the address of its first byte, and `[Guard_X]` is what lies there. |
| 34       | `dd 320.0`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Guard_Y:`                         | A name for the memory that follows. In the code, `Guard_Y` is the address of its first byte, and `[Guard_Y]` is what lies there. |
| 36       | `dd 200.0`                         | It writes a number into memory. `dd` means 4 bytes for each number. |
| 37       | `Look_X:`                          | A name for the memory that follows. In the code, `Look_X` is the address of its first byte, and `[Look_X]` is what lies there. |
| 38       | `dd 0.8`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `Look_Y:`                          | A name for the memory that follows. In the code, `Look_Y` is the address of its first byte, and `[Look_Y]` is what lies there. |
| 40       | `dd -0.6`                          | It writes a number into memory. `dd` means 4 bytes for each number. |
| 46       | `section .bss`                     | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 47       | `Way_X:`                           | A name for the memory that follows. In the code, `Way_X` is the address of its first byte, and `[Way_X]` is what lies there. |
| 48       | `resd 1`                           | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `Way_Y:`                           | A name for the memory that follows. In the code, `Way_Y` is the address of its first byte, and `[Way_Y]` is what lies there. |
| 50       | `resd 1`                           | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 56       | `section .text`                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 66       | `main:`                            | The function `main` begins here. What it does: Asks for 160 points if a guard sees them. |
| 67       | `.main_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 68       | `push rbx`                         | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `push r12`                         | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `push r14`                         | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 71       | `sub rsp, 48`                      | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 72       | `lea rcx, [Title]`                 | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `call Open_Screen`                 | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 74       | `.main_Next:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 75       | `call Next_Picture`                | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 76       | `test eax, eax`                    | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 77       | `jz .main_Close`                   | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 78       | `mov r12d, 20`                     | It puts the number 20 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 79       | `.main_Row:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 80       | `mov ebx, 20`                      | It puts the number 20 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 81       | `.main_Point:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 82       | `cvtsi2ss xmm2, ebx`               | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm2`. No flag changes. |
| 83       | `subss xmm2, [Guard_X]`            | It subtracts the number in memory at the place that is called `Guard_X` from `xmm2`. These are floats. The result stays in `xmm2`. No flag changes. |
| 84       | `movss [Way_X], xmm2`              | It copies the float (4 bytes) in `xmm2` into the memory at the place that is called `Way_X`. No flag changes. |
| 85       | `cvtsi2ss xmm3, r12d`              | It makes a float from the whole number: it takes the number in `r12d` and puts the result into `xmm3`. No flag changes. |
| 86       | `subss xmm3, [Guard_Y]`            | It subtracts the number in memory at the place that is called `Guard_Y` from `xmm3`. These are floats. The result stays in `xmm3`. No flag changes. |
| 87       | `movss [Way_Y], xmm3`              | It copies the float (4 bytes) in `xmm3` into the memory at the place that is called `Way_Y`. No flag changes. |
| 88       | `mov r14d, GRAY`                   | It puts the number `GRAY` (that is 0xFF5A5446) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 89       | `movss xmm0, [Look_X]`             | It reads a float (4 bytes) from the memory at the place that is called `Look_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 90       | `movss xmm1, [Look_Y]`             | It reads a float (4 bytes) from the memory at the place that is called `Look_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 91       | `call Dot`                         | It calls the function `Dot`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dot`. When `Dot` is done, its `ret` comes back to the next line. What `Dot` does: Measures how two arrows agree. |
| 92       | `xorps xmm1, xmm1`                 | It compares `xmm1` with itself, bit by bit. Equal bits give 0, so all of `xmm1` becomes 0. That is 0.0 as a float. No flag changes. |
| 93       | `comiss xmm0, xmm1`                | It compares the float in `xmm0` with the number in `xmm1`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 94       | `jbe .main_Draw`                   | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Draw`. If no, it simply goes on with the next line. |
| 95       | `mov r14d, GREEN`                  | It puts the number `GREEN` (that is 0xFF88FF39) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 96       | `.main_Draw:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Draw`. |
| 97       | `lea ecx, [rbx-5]`                 | It works out the address in `rbx` minus 5 and puts this address into `ecx`. It only calculates: it does not read the memory. No flag changes. |
| 98       | `lea edx, [r12-5]`                 | It works out the address in `r12` minus 5 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `mov r8d, 10`                      | It puts the number 10 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 100      | `mov r9d, 10`                      | It puts the number 10 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 101      | `mov dword [rsp+32], r14d`         | It copies the number in `r14d` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 102      | `call DrawRectangle`               | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 103      | `add ebx, 40`                      | It adds the number 40 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 104      | `cmp ebx, WIDTH`                   | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 105      | `jb .main_Point`                   | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 106      | `add r12d, 40`                     | It adds the number 40 to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 107      | `cmp r12d, HEIGHT`                 | It compares the number in `r12d` (4 bytes) with the number `HEIGHT` (that is 400). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 108      | `jb .main_Row`                     | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 109      | `mov ecx, 312`                     | It puts the number 312 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 110      | `mov edx, 192`                     | It puts the number 192 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 111      | `mov r8d, 16`                      | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 112      | `mov r9d, 16`                      | It puts the number 16 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 113      | `mov dword [rsp+32], RED`          | It copies the number `RED` (that is 0xFF3C28E6) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 114      | `call DrawRectangle`               | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 115      | `mov ecx, 320`                     | It puts the number 320 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 116      | `mov edx, 200`                     | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 117      | `mov r8d, 360`                     | It puts the number 360 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 118      | `mov r9d, 170`                     | It puts the number 170 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 119      | `mov dword [rsp+32], RED`          | It copies the number `RED` (that is 0xFF3C28E6) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 120      | `call DrawLine`                    | It calls the function `DrawLine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawLine`. When `DrawLine` is done, its `ret` comes back to the next line. What `DrawLine` does: draws a line. |
| 121      | `call Show_Picture`                | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 122      | `jmp .main_Next`                   | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 123      | `.main_Close:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 124      | `call Close_Screen`                | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 125      | `.main_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 126      | `xor eax, eax`                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 127      | `add rsp, 48`                      | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 128      | `pop r14`                          | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 129      | `pop r12`                          | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 130      | `pop rbx`                          | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 131      | `ret`                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `sight` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK074
PS> ..\engine\build.ps1 sight
Built: sight.exe
PS> gdb -q .\sight.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff691511450 in main ()
(gdb) x/i $rip
=> 0x7ff691511450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 74 sight
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 768, line 68: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff691511450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6918a35d0     140696980436432        r8  0x7df960           8255840              * rip    0x7ff691511451     <main+1>
  rbx 0x7ff6918a3490     140696980436112        r9  0x7d9e18           8232472                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1c9eca6e6a6d     31468326644333         cs     0x33               51
  rdx 0x7d8cc0           8228032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6918a3490    0x00007ff6915110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff691628180
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6918a3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff691511450` and is now `0x7ff691511451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 8a 91 f6 7f 00 00`. As a number that is `0x7ff6918a3490`.

#### Step 2 of 768, line 69: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff691511451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6918a35d0     140696980436432        r8  0x7df960           8255840              * rip    0x7ff691511453     <main+3>
  rbx 0x7ff6918a3490     140696980436112        r9  0x7d9e18           8232472                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1c9eca6e6a6d     31468326644333         cs     0x33               51
  rdx 0x7d8cc0           8228032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6918a3490
0x5ffe88:    0x00007ff6915110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff691628180    0x00000000005ffedc
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff691511451` and is now `0x7ff691511453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 768, line 70: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff691511453 <main+3>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff6918a35d0     140696980436432        r8  0x7df960           8255840              * rip    0x7ff691511455     <main+5>
  rbx 0x7ff6918a3490     140696980436112        r9  0x7d9e18           8232472                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1c9eca6e6a6d     31468326644333         cs     0x33               51
  rdx 0x7d8cc0           8228032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000000000    0x0000000000000001
0x5ffe80:    0x00007ff6918a3490    0x00007ff6915110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff691628180
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff691511453` and is now `0x7ff691511455`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 4 of 768, line 71: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff691511455 <main+5>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6918a35d0     140696980436432        r8  0x7df960           8255840              * rip    0x7ff691511459     <main+9>
  rbx 0x7ff6918a3490     140696980436112        r9  0x7d9e18           8232472              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1c9eca6e6a6d     31468326644333         cs     0x33               51
  rdx 0x7d8cc0           8228032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 48 = 6291008 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe40`. `rip` was `0x7ff691511455` and is now `0x7ff691511459`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 768, line 72: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff691511459 <main+9>:    lea    rcx,[rip+0x119ba0]        # 0x7ff69162b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6918a35d0     140696980436432        r8  0x7df960           8255840              * rip    0x7ff691511460     <main+16>
  rbx 0x7ff6918a3490     140696980436112        r9  0x7d9e18           8232472                eflags 0x202              [ IF ]
* rcx 0x7ff69162b000     140696977846272        r10 0x1c9eca6e6a6d     31468326644333         cs     0x33               51
  rdx 0x7d8cc0           8228032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff69162b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff69162b000`. `rip` was `0x7ff691511459` and is now `0x7ff691511460`. The instruction is 7 bytes long (`48 8d 0d a0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 768, line 73: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff691511460 <main+16>:    call   0x7ff691513800 <Open_Screen>
(gdb) nexti
[New Thread 22416.0x5b60]
[New Thread 22416.0x5f60]
[New Thread 22416.0x56fc]
[New Thread 22416.0x43b0]
[Thread 22416.0x43b0 exited with code 0]
[New Thread 22416.0x718]
[New Thread 22416.0x3aa8]
[New Thread 22416.0x6464]
[New Thread 22416.0x6a34]
[Thread 22416.0x6a34 exited with code 0]
[Thread 22416.0x718 exited with code 1]
[New Thread 22416.0xf3c]
[New Thread 22416.0x6268]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff691511465     <main.main_Next>
  rbx 0x7ff6918a3490     140696980436112      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x32, 0x2d, 0x76, 0x65, 0x63, 0x74, 0x6f}, v8_half = {0x35, 0x32, 0x2d, 0x76, 0x65, 0x63, 0x74, 0x6f}, v4_float = {0x320035, 0x76002d, 0x630065, 0x6f0074}, v2_double = {0x76002d00320035, 0x6f007400630065}, v16_int8 = {0x35, 0x0, 0x32, 0x0, 0x2d, 0x0, 0x76, 0x0, 0x65, 0x0, 0x63, 0x0, 0x74, 0x0, 0x6f, 0x0}, v8_int16 = {0x35, 0x32, 0x2d, 0x76, 0x65, 0x63, 0x74, 0x6f}, v4_int32 = {0x320035, 0x76002d, 0x630065, 0x6f0074}, v2_int64 = {0x76002d00320035, 0x6f007400630065}, uint128 = 0x6f0074006300650076002d00320035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6918a35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff69162b000` and is now `0x3c`. `rdx` was `0x7d8cc0` and is now `0x71c18690`. `r8` was `0x7df960` and is now `0xe3830d20`. `r9` was `0x7d9e18` and is now `0xbeeb8da01859f727`. `r10` was `0x1c9eca6e6a6d` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff691511460` and is now `0x7ff691511465`. The instruction is 5 bytes long (`e8 9b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 768, line 75: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff691511465 <main.main_Next>:    call   0x7ff691513825 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69151146a     <main.main_Next+5>
  rbx 0x7ff6918a3490     140696980436112      * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x3c` and is now `0x5ffdb0`. `rdx` was `0x71c18690` and is now `0x0`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x10000`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x246`. `rip` was `0x7ff691511465` and is now `0x7ff69151146a`. The instruction is 5 bytes long (`e8 bb 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 768, line 76: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff69151146a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69151146c     <main.main_Next+7>
  rbx 0x7ff6918a3490     140696980436112        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff69151146a` and is now `0x7ff69151146c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 768, line 77: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff69151146c <main.main_Next+7>:    je     0x7ff691511559 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511472     <main.main_Next+13>
  rbx 0x7ff6918a3490     140696980436112        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff69151146c` and is now `0x7ff691511472`. The instruction is 6 bytes long (`0f 84 e7 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 768, line 78: `mov r12d, 20`

*begin at the top*

```text
(gdb) x/i $rip
=> 0x7ff691511472 <main.main_Next+13>:    mov    r12d,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511478     <main.main_Row>
  rbx 0x7ff6918a3490     140696980436112        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It puts the number 20 (in hex `0x14`) into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x14`. `rip` was `0x7ff691511472` and is now `0x7ff691511478`. The instruction is 6 bytes long (`41 bc 14 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 768, line 80: `mov ebx, 20`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x7ff691511478 <main.main_Row>:    mov    ebx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69151147d     <main.main_Point>
* rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It puts the number 20 (in hex `0x14`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0x918a3490`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6918a3490` and is now `0x14`. `rip` was `0x7ff691511478` and is now `0x7ff69151147d`. The instruction is 5 bytes long (`bb 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 768, line 82: `cvtsi2ss xmm2, ebx`

*load X of the point*

```text
(gdb) x/i $rip
=> 0x7ff69151147d <main.main_Point>:    cvtsi2ss xmm2,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511481     <main.main_Point+4>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff69151147d` and is now `0x7ff691511481`. The instruction is 4 bytes long (`f3 0f 2a d3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 768, line 83: `subss xmm2, [Guard_X]`

*way from the guard, across*

```text
(gdb) x/i $rip
=> 0x7ff691511481 <main.main_Point+4>:    subss  xmm2,DWORD PTR [rip+0x119b90]        # 0x7ff69162b019 <Guard_X>
(gdb) x/4xb 0x7ff69162b019
0x7ff69162b019 <Guard_X>:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511489     <main.main_Point+12>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff69162b019
0x7ff69162b019 <Guard_X>:    0x00    0x00    0xa0    0x43
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69162b019`. That is the place that we call `Guard_X`. It calculates with the lowest float of each register: 20 − 320 = -300. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff691511481` and is now `0x7ff691511489`. The instruction is 8 bytes long (`f3 0f 5c 15 90 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69162b019` (`Guard_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 14 of 768, line 84: `movss [Way_X], xmm2`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff691511489 <main.main_Point+12>:    movss  DWORD PTR [rip+0x16eb9f],xmm2        # 0x7ff691680030 <Way_X>
(gdb) x/4xb 0x7ff691680030
0x7ff691680030 <Way_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511491     <main.main_Point+20>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff691680030
0x7ff691680030 <Way_X>:    0x00    0x00    0x96    0xc3
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff691680030`. It copies one float, 4 bytes, from `xmm2` into the memory at `[Way_X]`. The number is -300.
- **Registers:**  `rip` was `0x7ff691511489` and is now `0x7ff691511491`. The instruction is 8 bytes long (`f3 0f 11 15 9f eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff691680030` were `00 00 00 00` and are now `00 00 96 c3`. The lowest byte stands first. As a float that is -300.

#### Step 15 of 768, line 85: `cvtsi2ss xmm3, r12d`

*load Y of the point*

```text
(gdb) x/i $rip
=> 0x7ff691511491 <main.main_Point+20>:    cvtsi2ss xmm3,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff691511496     <main.main_Point+25>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41a00000, 0x0, 0x0, 0x0}, v2_double = {0x41a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41a00000, 0x0}, uint128 = 0x41a00000}
```

- **What:** It makes a float from the whole number 20. The result 20 goes into `xmm3`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff691511491` and is now `0x7ff691511496`. The instruction is 5 bytes long (`f3 41 0f 2a dc`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 768, line 86: `subss xmm3, [Guard_Y]`

*way from the guard, down*

```text
(gdb) x/i $rip
=> 0x7ff691511496 <main.main_Point+25>:    subss  xmm3,DWORD PTR [rip+0x119b7f]        # 0x7ff69162b01d <Guard_Y>
(gdb) x/4xb 0x7ff69162b01d
0x7ff69162b01d <Guard_Y>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff69151149e     <main.main_Point+33>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff69162b01d
0x7ff69162b01d <Guard_Y>:    0x00    0x00    0x48    0x43
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69162b01d`. That is the place that we call `Guard_Y`. It calculates with the lowest float of each register: 20 − 200 = -180. The result goes into the lowest 4 bytes of `xmm3`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff691511496` and is now `0x7ff69151149e`. The instruction is 8 bytes long (`f3 0f 5c 1d 7f 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69162b01d` (`Guard_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 17 of 768, line 87: `movss [Way_Y], xmm3`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff69151149e <main.main_Point+33>:    movss  DWORD PTR [rip+0x16eb8e],xmm3        # 0x7ff691680034 <Way_Y>
(gdb) x/4xb 0x7ff691680034
0x7ff691680034 <Way_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114a6     <main.main_Point+41>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff691680034
0x7ff691680034 <Way_Y>:    0x00    0x00    0x34    0xc3
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3340000, 0x0, 0x0, 0x0}, v2_double = {0xc3340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3340000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3340000, 0x0}, uint128 = 0xc3340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff691680034`. It copies one float, 4 bytes, from `xmm3` into the memory at `[Way_Y]`. The number is -180.
- **Registers:**  `rip` was `0x7ff69151149e` and is now `0x7ff6915114a6`. The instruction is 8 bytes long (`f3 0f 11 1d 8e eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff691680034` were `00 00 00 00` and are now `00 00 34 c3`. The lowest byte stands first. As a float that is -180.

#### Step 18 of 768, line 88: `mov r14d, GRAY`

*expect that it is not seen*

```text
(gdb) x/i $rip
=> 0x7ff6915114a6 <main.main_Point+41>:    mov    r14d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114ac     <main.main_Point+47>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s… * r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It puts the number `0xff5a5446` into `r14d`. That fills 4 bytes. Before, `r14d` held `0`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0xff5a5446`. `rip` was `0x7ff6915114a6` and is now `0x7ff6915114ac`. The instruction is 6 bytes long (`41 be 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 768, line 89: `movss xmm0, [Look_X]`

*load where it looks, across*

```text
(gdb) x/i $rip
=> 0x7ff6915114ac <main.main_Point+47>:    movss  xmm0,DWORD PTR [rip+0x119b6d]        # 0x7ff69162b021 <Look_X>
(gdb) x/4xb 0x7ff69162b021
0x7ff69162b021 <Look_X>:    0xcd    0xcc    0x4c    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114b4     <main.main_Point+55>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff69162b021
0x7ff69162b021 <Look_X>:    0xcd    0xcc    0x4c    0x3f
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69162b021`. That is the place that we call `Look_X`. It copies one float, 4 bytes, from the memory at `[Look_X]` into `xmm0`. The number is 0.8. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6915114ac` and is now `0x7ff6915114b4`. The instruction is 8 bytes long (`f3 0f 10 05 6d 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69162b021` (`Look_X`): `cd cc 4c 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8.

#### Step 20 of 768, line 90: `movss xmm1, [Look_Y]`

*load where it looks, down*

```text
(gdb) x/i $rip
=> 0x7ff6915114b4 <main.main_Point+55>:    movss  xmm1,DWORD PTR [rip+0x119b69]        # 0x7ff69162b025 <Look_Y>
(gdb) x/4xb 0x7ff69162b025
0x7ff69162b025 <Look_Y>:    0x9a    0x99    0x19    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114bc     <main.main_Point+63>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff69162b025
0x7ff69162b025 <Look_Y>:    0x9a    0x99    0x19    0xbf
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf19999a, 0x0, 0x0, 0x0}, v2_double = {0xbf19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xbf19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf19999a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf19999a, 0x0}, uint128 = 0xbf19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff69162b025`. That is the place that we call `Look_Y`. It copies one float, 4 bytes, from the memory at `[Look_Y]` into `xmm1`. The number is -0.6. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6915114b4` and is now `0x7ff6915114bc`. The instruction is 8 bytes long (`f3 0f 10 0d 69 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff69162b025` (`Look_Y`): `9a 99 19 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.6.

#### Step 21 of 768, line 91: `call Dot`

*do both arrows agree?*

```text
(gdb) x/i $rip
=> 0x7ff6915114bc <main.main_Point+63>:    call   0x7ff691514551 <Dot>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114c1     <main.main_Point+68>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3040000, 0x0, 0x0, 0x0}, v2_double = {0xc3040000, 0x0}, v16_int8 = {0x0, 0x0, 0x4, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3040000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3040000, 0x0}, uint128 = 0xc3040000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d80001, 0x0, 0x0, 0x0}, v2_double = {0x42d80001, 0x0}, v16_int8 = {0x1, 0x0, 0xd8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x42d8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d80001, 0x0, 0x0, 0x0}, v2_int64 = {0x42d80001, 0x0}, uint128 = 0x42d80001}
```

- **What:** It calls a function that we did not write: `Dot`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -132. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6915114bc` and is now `0x7ff6915114c1`. The instruction is 5 bytes long (`e8 90 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 768, line 92: `xorps xmm1, xmm1`

*load 0*

```text
(gdb) x/i $rip
=> 0x7ff6915114c1 <main.main_Point+68>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114c4     <main.main_Point+71>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x7ff6915114c1` and is now `0x7ff6915114c4`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 768, line 93: `comiss xmm0, xmm1`

*is the result above 0?*

```text
(gdb) x/i $rip
=> 0x7ff6915114c4 <main.main_Point+71>:    comiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114c7     <main.main_Point+74>
  rbx 0x14               20                     r9  0x10000            65536                * eflags 0x203              [ CF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3040000, 0x0, 0x0, 0x0}, v2_double = {0xc3040000, 0x0}, v16_int8 = {0x0, 0x0, 0x4, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc304, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3040000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3040000, 0x0}, uint128 = 0xc3040000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: -132 and 0. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff6915114c4` and is now `0x7ff6915114c7`. The instruction is 3 bytes long (`0f 2f c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 768, line 94: `jbe .main_Draw`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6915114c7 <main.main_Point+74>:    jbe    0x7ff6915114cf <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114cf     <main.main_Draw>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6915114c7` and is now `0x7ff6915114cf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 768, line 97: `lea ecx, [rbx-5]`

*its left edge*

```text
(gdb) x/i $rip
=> 0x7ff6915114cf <main.main_Draw>:    lea    ecx,[rbx-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114d2     <main.main_Draw+3>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x203              [ CF IF ]
* rcx 0xf                15                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0xf`. `rip` was `0x7ff6915114cf` and is now `0x7ff6915114d2`. The instruction is 3 bytes long (`8d 4b fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 768, line 98: `lea edx, [r12-5]`

*its top edge*

```text
(gdb) x/i $rip
=> 0x7ff6915114d2 <main.main_Draw+3>:    lea    edx,[r12-0x5]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6915114d7     <main.main_Draw+8>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0xf                15                     r10 0x0                0                      cs     0x33               51
* rdx 0xf                15                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds 20 (in hex `0x14`). The result 15 (in hex `0xf`) goes into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0xf`. `rip` was `0x7ff6915114d2` and is now `0x7ff6915114d7`. The instruction is 5 bytes long (`41 8d 54 24 fb`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 768, line 99: `mov r8d, 10`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6915114d7 <main.main_Draw+8>:    mov    r8d,0xa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0xa                10                   * rip    0x7ff6915114dd     <main.main_Draw+14>
  rbx 0x14               20                     r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0xf                15                     r10 0x0                0                      cs     0x33               51
  rdx 0xf                15                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x14               20                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x7d8cc0           8228032                es     0x2b               43
  rbp 0x7ff6918a3498     <__native_startup_s…   r14 0xff5a5446         4284109894             fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7d8850           8226896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6918a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000000    0x0000000000000001
(gdb) x/41xb 0x7ff69162b000
0x7ff69162b000 <__data_start__>:    0x57    0x68    0x61    0x74    0x20    0x64    0x6f    0x65
0x7ff69162b008 <__data_start__+8>:    0x73    0x20    0x74    0x68    0x65    0x20    0x67    0x75
0x7ff69162b010 <__data_start__+16>:    0x61    0x72    0x64    0x20    0x73    0x65    0x65    0x3f
0x7ff69162b018 <__data_start__+24>:    0x00    0x00    0x00    0xa0    0x43    0x00    0x00    0x48
0x7ff69162b020 <Guard_Y+3>:    0x43    0xcd    0xcc    0x4c    0x3f    0x9a    0x99    0x19
0x7ff69162b028 <Look_Y+3>:    0xbf
```

- **What:** It puts the number 10 (in hex `0xa`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xa`. `rip` was `0x7ff6915114d7` and is now `0x7ff6915114dd`. The instruction is 6 bytes long (`41 b8 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 27 of the 768 steps of `sight`.** You find all of them in the extra book [52-vectors.pdf](../textbook/steps/52-vectors.pdf).

---

## More Programs

The extra book [52-vectors.pdf](../textbook/steps/52-vectors.pdf) shows the steps of the other programs of this chapter, too: `broken` (649), `cone` (845), `fixed` (768), `hunter` (136), `side` (869).

[Back to Week 74](WEEK074.md)
