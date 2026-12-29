# Week 75a: Every Line and Every Step in GDB

This is the second notebook of [Week 75](WEEK075.md), *Projection: Why Far Things Are Small*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `points.asm`: the source code

```nasm
;
; FILE: points.asm
;
; DESCRIPTION:
; Shows how far things get small on the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen
extern To_Screen                                                ; finds the point on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "depth %5.0f   x %6.1f   y %6.1f", 10, 0            ; one line
To_The_Right:
  dd        50.0                                                ; units to the right
Up:
  dd        50.0                                                ; units to the top
Depths:
  dd        50.0, 100.0, 200.0                                  ; units to the front
  dd        400.0, 800.0, 100000.0                              ; and much farther
Depths_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Found_X:
  resd      1                                                   ; X on the screen
Found_Y:
  resd      1                                                   ; Y on the screen

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves one point farther and farther away.
;
; @details It comes nearer to the middle, 320 and 200.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Depths]                                       ; begin with the first depth
.main_Next:
  movss     xmm0, [To_The_Right]                                ; load the way to the right
  movss     xmm1, [Up]                                          ; load the way to the top
  movss     xmm2, [rbx]                                         ; load the way to the front
  call      To_Screen                                           ; where is it on the screen?
  movss     [Found_X], xmm0                                     ; keep X
  movss     [Found_Y], xmm1                                     ; keep Y
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Found_X]                                     ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Found_Y]                                     ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next depth
  lea       rax, [Depths_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                  | **What it does**                                             |
| -------- | ----------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern printf`                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern To_Screen`                        | `To_Screen` is not in this file. The linker finds it in another file. |
| 19       | `global main`                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Form:`                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 27       | `db "depth %5.0f x %6.1f y %6.1f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `To_The_Right:`                           | A name for the memory that follows. In the code, `To_The_Right` is the address of its first byte, and `[To_The_Right]` is what lies there. |
| 29       | `dd 50.0`                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `Up:`                                     | A name for the memory that follows. In the code, `Up` is the address of its first byte, and `[Up]` is what lies there. |
| 31       | `dd 50.0`                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 32       | `Depths:`                                 | A name for the memory that follows. In the code, `Depths` is the address of its first byte, and `[Depths]` is what lies there. |
| 33       | `dd 50.0, 100.0, 200.0`                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 34       | `dd 400.0, 800.0, 100000.0`               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `Depths_End:`                             | A name for the memory that follows. In the code, `Depths_End` is the address of its first byte, and `[Depths_End]` is what lies there. |
| 41       | `section .bss`                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `Found_X:`                                | A name for the memory that follows. In the code, `Found_X` is the address of its first byte, and `[Found_X]` is what lies there. |
| 43       | `resd 1`                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 44       | `Found_Y:`                                | A name for the memory that follows. In the code, `Found_Y` is the address of its first byte, and `[Found_Y]` is what lies there. |
| 45       | `resd 1`                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 51       | `section .text`                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                                   | The function `main` begins here. What it does: Moves one point farther and farther away. |
| 62       | `.main_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `push rbx`                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `sub rsp, 32`                             | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 65       | `lea rbx, [Depths]`                       | It works out the address of `Depths` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `.main_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `movss xmm0, [To_The_Right]`              | It reads a float (4 bytes) from the memory at the place that is called `To_The_Right` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 68       | `movss xmm1, [Up]`                        | It reads a float (4 bytes) from the memory at the place that is called `Up` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 69       | `movss xmm2, [rbx]`                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 70       | `call To_Screen`                          | It calls the function `To_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Screen`. When `To_Screen` is done, its `ret` comes back to the next line. What `To_Screen` does: Finds the point on the screen. |
| 71       | `movss [Found_X], xmm0`                   | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Found_X`. No flag changes. |
| 72       | `movss [Found_Y], xmm1`                   | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Found_Y`. No flag changes. |
| 73       | `lea rcx, [Form]`                         | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `cvtss2sd xmm1, [rbx]`                    | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm1`. No flag changes. |
| 75       | `movq rdx, xmm1`                          | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 76       | `cvtss2sd xmm2, [Found_X]`                | It makes a double from the float: it takes the number in memory at the place that is called `Found_X` and puts the result into `xmm2`. No flag changes. |
| 77       | `movq r8, xmm2`                           | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 78       | `cvtss2sd xmm3, [Found_Y]`                | It makes a double from the float: it takes the number in memory at the place that is called `Found_Y` and puts the result into `xmm3`. No flag changes. |
| 79       | `movq r9, xmm3`                           | It copies 64 bits from `xmm3` into `r9`, just as they are. Nothing is converted. No flag changes. |
| 80       | `call printf`                             | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 81       | `add rbx, 4`                              | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 82       | `lea rax, [Depths_End]`                   | It works out the address of `Depths_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `cmp rbx, rax`                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 84       | `jb .main_Next`                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 85       | `.main_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 86       | `xor eax, eax`                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 87       | `add rsp, 32`                             | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 88       | `pop rbx`                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 89       | `ret`                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `points` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK075
PS> ..\engine\build.ps1 points
Built: points.exe
PS> gdb -q .\points.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6c5de1450 in main ()
(gdb) x/i $rip
=> 0x7ff6c5de1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 75 points
```

#### Step 1 of 115, line 63: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1451     <main+1>
  rbx 0x7ff6c6173490     140697862091920        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ef8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6c6173490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6c5de1450` and is now `0x7ff6c5de1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 17 c6 f6 7f 00 00`. As a number that is `0x7ff6c6173490`.

#### Step 2 of 115, line 64: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1455     <main+5>
  rbx 0x7ff6c6173490     140697862091920        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6c5de1451` and is now `0x7ff6c5de1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 115, line 65: `lea rbx, [Depths]`

*begin with the first depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1455 <main+5>:    lea    rbx,[rip+0x119bcd]        # 0x7ff6c5efb029 <Depths>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de145c     <main.main_Next>
* rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb029` goes into `rbx`. This is the address of `Depths`.
- **Registers:**  `rbx` was `0x7ff6c6173490` and is now `0x7ff6c5efb029`. `rip` was `0x7ff6c5de1455` and is now `0x7ff6c5de145c`. The instruction is 7 bytes long (`48 8d 1d cd 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 5 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 6 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb029
0x7ff6c5efb029 <Depths>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb029
0x7ff6c5efb029 <Depths>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb029`. That is the address: `0x7ff6c5efb029`. That is the place that we call `Depths`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb029` (`Depths`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 7 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40cccccd, 0x0, 0x0, 0x0}, v2_double = {0x40cccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x40cc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40cccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x40cccccd, 0x0}, uint128 = 0x40cccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 640. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0x20    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 640.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 00 00` and are now `00 00 20 44`. The lowest byte stands first. As a float that is 640.

#### Step 9 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0xc2
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2f00000, 0x0, 0x0, 0x0}, v2_double = {0xc2f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2f00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2f00000, 0x0}, uint128 = 0xc2f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is -120.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 00 00` and are now `00 00 f0 c2`. The lowest byte stands first. As a float that is -120.

#### Step 10 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb029
0x7ff6c5efb029 <Depths>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x768a60           7768672                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb029
0x7ff6c5efb029 <Depths>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40490000, 0x0, 0x0}, v2_double = {0x4049000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x49, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40490000, 0x0, 0x0}, v2_int64 = {0x4049000000000000, 0x0}, uint128 = 0x4049000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb029`. That is the address: `0x7ff6c5efb029`. That is the place that we call `Depths`. It makes a double (8 bytes) from the float 50. The result is 50. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb029` (`Depths`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 12 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
* rdx 0x4049000000000000 4632233691727265792    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40490000, 0x0, 0x0}, v2_double = {0x4049000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x49, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4049, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40490000, 0x0, 0x0}, v2_int64 = {0x4049000000000000, 0x0}, uint128 = 0x4049000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4049000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x768a60` and is now `0x4049000000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0x20    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x76e810           7792656              * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x4049000000000000 4632233691727265792    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0x20    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40840000, 0x0, 0x0}, v2_double = {0x4084000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x84, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40840000, 0x0, 0x0}, v2_int64 = {0x4084000000000000, 0x0}, uint128 = 0x4084000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 640. The result is 640. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `00 00 20 44`. The lowest byte stands first. Reading does not change them. As a float that is 640.

#### Step 14 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240      * r8  0x4084000000000000 4648840715353194496  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x4049000000000000 4632233691727265792    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40840000, 0x0, 0x0}, v2_double = {0x4084000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x84, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4084, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40840000, 0x0, 0x0}, v2_int64 = {0x4084000000000000, 0x0}, uint128 = 0x4084000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4084000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x76e810` and is now `0x4084000000000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x4084000000000000 4648840715353194496  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb029     140697859502121        r9  0x769bb8           7773112                eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x4049000000000000 4632233691727265792    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0xc2
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc05e0000, 0x0, 0x0}, v2_double = {0xc05e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc05e0000, 0x0, 0x0}, v2_int64 = {0xc05e000000000000, 0x0}, uint128 = 0xc05e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float -120. The result is -120. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `00 00 f0 c2`. The lowest byte stands first. Reading does not change them. As a float that is -120.

#### Step 16 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c61735d0     140697862092240        r8  0x4084000000000000 4648840715353194496  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb029     140697859502121      * r9  0xc05e000000000000 -4585227370616586240   eflags 0x206              [ PF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x2b2e9d68b45      2967450585925          cs     0x33               51
  rdx 0x4049000000000000 4632233691727265792    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6c6173490
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xc05e0000, 0x0, 0x0}, v2_double = {0xc05e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0xc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0xc05e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xc05e0000, 0x0, 0x0}, v2_int64 = {0xc05e000000000000, 0x0}, uint128 = 0xc05e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0xc05e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x769bb8` and is now `0xc05e000000000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb029     140697859502121      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff881           6289537                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xebbb9b96, 0x3e3e3b27, 0x0, 0x0}, v2_double = {0x3e3e3b27ebbb9b96, 0x0}, v16_int8 = {0x96, 0x9b, 0xbb, 0xeb, 0x27, 0x3b, 0x3e, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xebbb9b96, 0x3e3e3b27, 0x0, 0x0}, v2_int64 = {0x3e3e3b27ebbb9b96, 0x0}, uint128 = 0x3e3e3b27ebbb9b96}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_double = {0x3e2de6dfcd935d38, 0x0}, v16_int8 = {0x38, 0x5d, 0x93, 0xcd, 0xdf, 0xe6, 0x2d, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_int64 = {0x3e2de6dfcd935d38, 0x0}, uint128 = 0x3e2de6dfcd935d38}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c61735d0` and is now `0x22`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x4049000000000000` and is now `0x10000`. `r8` was `0x4084000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0xc05e000000000000` and is now `0x2042`. `r10` was `0x2b2e9d68b45` and is now `0x5ff881`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb029`. The processor calculates 0x7ff6c5efb029 + 4 = 0x7ff6c5efb02d and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb029` and is now `0x7ff6c5efb02d`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb02d`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb02d − 0x7ff6c5efb041 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de145c     <main.main_Next>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 23 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 24 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb02d
0x7ff6c5efb02d <Depths+4>:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb02d
0x7ff6c5efb02d <Depths+4>:    0x00    0x00    0xc8    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c80000, 0x0, 0x0, 0x0}, v2_double = {0x42c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c80000, 0x0}, uint128 = 0x42c80000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb02d`. That is the address: `0x7ff6c5efb02d`. That is the place that we call `Depths+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 100. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb02d` (`Depths+4`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 25 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43f00000, 0x0, 0x0, 0x0}, v2_double = {0x43f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43f00000, 0x0}, uint128 = 0x43f00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x404ccccd, 0x0, 0x0, 0x0}, v2_double = {0x404ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x404c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x404ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x404ccccd, 0x0}, uint128 = 0x404ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 480. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0x20    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xf0    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43f00000, 0x0, 0x0, 0x0}, v2_double = {0x43f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43f00000, 0x0}, uint128 = 0x43f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 480.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 20 44` and are now `00 00 f0 43`. The lowest byte stands first. As a float that is 480.

#### Step 27 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 40.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 f0 c2` and are now `00 00 20 42`. The lowest byte stands first. As a float that is 40.

#### Step 28 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb02d
0x7ff6c5efb02d <Depths+4>:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb02d
0x7ff6c5efb02d <Depths+4>:    0x00    0x00    0xc8    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40590000, 0x0, 0x0}, v2_double = {0x4059000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x59, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40590000, 0x0, 0x0}, v2_int64 = {0x4059000000000000, 0x0}, uint128 = 0x4059000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb02d`. That is the address: `0x7ff6c5efb02d`. That is the place that we call `Depths+4`. It makes a double (8 bytes) from the float 100. The result is 100. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb02d` (`Depths+4`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 30 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
* rdx 0x4059000000000000 4636737291354636288    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40590000, 0x0, 0x0}, v2_double = {0x4059000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x59, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4059, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40590000, 0x0, 0x0}, v2_int64 = {0x4059000000000000, 0x0}, uint128 = 0x4059000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4059000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4059000000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xf0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4059000000000000 4636737291354636288    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xf0    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x407e0000, 0x0, 0x0}, v2_double = {0x407e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x407e0000, 0x0, 0x0}, v2_int64 = {0x407e000000000000, 0x0}, uint128 = 0x407e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 480. The result is 480. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `00 00 f0 43`. The lowest byte stands first. Reading does not change them. As a float that is 480.

#### Step 32 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145      * r8  0x407e000000000000 4647151865492930560  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4059000000000000 4636737291354636288    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x407e0000, 0x0, 0x0}, v2_double = {0x407e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x407e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x407e0000, 0x0, 0x0}, v2_int64 = {0x407e000000000000, 0x0}, uint128 = 0x407e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x407e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x407e000000000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x407e000000000000 4647151865492930560  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb02d     140697859502125        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4059000000000000 4636737291354636288    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40440000, 0x0, 0x0}, v2_double = {0x4044000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x44, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40440000, 0x0, 0x0}, v2_int64 = {0x4044000000000000, 0x0}, uint128 = 0x4044000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float 40. The result is 40. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 34 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x407e000000000000 4647151865492930560  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb02d     140697859502125      * r9  0x4044000000000000 4630826316843712512    eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4059000000000000 4636737291354636288    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4049000000000000
0x5ffe70:    0x4084000000000000    0xc05e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40440000, 0x0, 0x0}, v2_double = {0x4044000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x44, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4044, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40440000, 0x0, 0x0}, v2_int64 = {0x4044000000000000, 0x0}, uint128 = 0x4044000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4044000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4044000000000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb02d     140697859502125      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8f88, 0xf798, 0xfbcf, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8f88, 0xf798, 0xfbcf, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7988f88, 0x3e34fbcf, 0x0, 0x0}, v2_double = {0x3e34fbcff7988f88, 0x0}, v16_int8 = {0x88, 0x8f, 0x98, 0xf7, 0xcf, 0xfb, 0x34, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8f88, 0xf798, 0xfbcf, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7988f88, 0x3e34fbcf, 0x0, 0x0}, v2_int64 = {0x3e34fbcff7988f88, 0x0}, uint128 = 0x3e34fbcff7988f88}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_double = {0x3e28eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x28, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_int64 = {0x3e28eb0fd5facdae, 0x0}, uint128 = 0x3e28eb0fd5facdae}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x22`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x4059000000000000` and is now `0x10000`. `r8` was `0x407e000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4044000000000000` and is now `0x2042`. `r10` was `0x5ff881` and is now `0x5ff880`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb02d`. The processor calculates 0x7ff6c5efb02d + 4 = 0x7ff6c5efb031 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb02d` and is now `0x7ff6c5efb031`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb031`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb031 − 0x7ff6c5efb041 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de145c     <main.main_Next>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 41 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 42 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb031
0x7ff6c5efb031 <Depths+8>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb031
0x7ff6c5efb031 <Depths+8>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb031`. That is the address: `0x7ff6c5efb031`. That is the place that we call `Depths+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb031` (`Depths+8`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 43 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fcccccd, 0x0, 0x0, 0x0}, v2_double = {0x3fcccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3fcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fcccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3fcccccd, 0x0}, uint128 = 0x3fcccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 400. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xf0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 400.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 f0 43` and are now `00 00 c8 43`. The lowest byte stands first. As a float that is 400.

#### Step 45 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42f00000, 0x0, 0x0, 0x0}, v2_double = {0x42f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42f00000, 0x0}, uint128 = 0x42f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 120.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 20 42` and are now `00 00 f0 42`. The lowest byte stands first. As a float that is 120.

#### Step 46 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb031
0x7ff6c5efb031 <Depths+8>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb031
0x7ff6c5efb031 <Depths+8>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb031`. That is the address: `0x7ff6c5efb031`. That is the place that we call `Depths+8`. It makes a double (8 bytes) from the float 200. The result is 200. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb031` (`Depths+8`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 48 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4069000000000000 4641240890982006784    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4069000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4069000000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4069000000000000 4641240890982006784    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 400. The result is 400. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 50 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145      * r8  0x4079000000000000 4645744490609377280  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4069000000000000 4641240890982006784    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4079000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4079000000000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4079000000000000 4645744490609377280  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb031     140697859502129        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4069000000000000 4641240890982006784    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x405e0000, 0x0, 0x0}, v2_double = {0x405e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x405e0000, 0x0, 0x0}, v2_int64 = {0x405e000000000000, 0x0}, uint128 = 0x405e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float 120. The result is 120. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 52 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4079000000000000 4645744490609377280  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb031     140697859502129      * r9  0x405e000000000000 4638144666238189568    eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4069000000000000 4641240890982006784    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4059000000000000
0x5ffe70:    0x407e000000000000    0x4044000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x405e0000, 0x0, 0x0}, v2_double = {0x405e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x405e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x405e0000, 0x0, 0x0}, v2_int64 = {0x405e000000000000, 0x0}, uint128 = 0x405e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x405e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x405e000000000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb031     140697859502129      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xebbb9b96, 0x3e3e3b27, 0x0, 0x0}, v2_double = {0x3e3e3b27ebbb9b96, 0x0}, v16_int8 = {0x96, 0x9b, 0xbb, 0xeb, 0x27, 0x3b, 0x3e, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9b96, 0xebbb, 0x3b27, 0x3e3e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xebbb9b96, 0x3e3e3b27, 0x0, 0x0}, v2_int64 = {0x3e3e3b27ebbb9b96, 0x0}, uint128 = 0x3e3e3b27ebbb9b96}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_double = {0x3e2de6dfcd935d38, 0x0}, v16_int8 = {0x38, 0x5d, 0x93, 0xcd, 0xdf, 0xe6, 0x2d, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_int64 = {0x3e2de6dfcd935d38, 0x0}, uint128 = 0x3e2de6dfcd935d38}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x22`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x4069000000000000` and is now `0x10000`. `r8` was `0x4079000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x405e000000000000` and is now `0x2042`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb031`. The processor calculates 0x7ff6c5efb031 + 4 = 0x7ff6c5efb035 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb031` and is now `0x7ff6c5efb035`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb035`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb035 − 0x7ff6c5efb041 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de145c     <main.main_Next>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 59 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 60 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb035
0x7ff6c5efb035 <Depths+12>:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb035
0x7ff6c5efb035 <Depths+12>:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c80000, 0x0, 0x0, 0x0}, v2_double = {0x43c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c80000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c80000, 0x0}, uint128 = 0x43c80000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb035`. That is the address: `0x7ff6c5efb035`. That is the place that we call `Depths+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 400. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb035` (`Depths+12`): `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 61 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43b40000, 0x0, 0x0, 0x0}, v2_double = {0x43b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x43b40000, 0x0}, uint128 = 0x43b40000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3f4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4ccccd, 0x0}, uint128 = 0x3f4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 360. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43b40000, 0x0, 0x0, 0x0}, v2_double = {0x43b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x43b40000, 0x0}, uint128 = 0x43b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 360.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 c8 43` and are now `00 00 b4 43`. The lowest byte stands first. As a float that is 360.

#### Step 63 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43200000, 0x0, 0x0, 0x0}, v2_double = {0x43200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4320, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43200000, 0x0, 0x0, 0x0}, v2_int64 = {0x43200000, 0x0}, uint128 = 0x43200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 160.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 f0 42` and are now `00 00 20 43`. The lowest byte stands first. As a float that is 160.

#### Step 64 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb035
0x7ff6c5efb035 <Depths+12>:    0x00    0x00    0xc8    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb035
0x7ff6c5efb035 <Depths+12>:    0x00    0x00    0xc8    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb035`. That is the address: `0x7ff6c5efb035`. That is the place that we call `Depths+12`. It makes a double (8 bytes) from the float 400. The result is 400. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb035` (`Depths+12`): `00 00 c8 43`. The lowest byte stands first. Reading does not change them. As a float that is 400.

#### Step 66 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4079000000000000 4645744490609377280    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40790000, 0x0, 0x0}, v2_double = {0x4079000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x79, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4079, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40790000, 0x0, 0x0}, v2_int64 = {0x4079000000000000, 0x0}, uint128 = 0x4079000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4079000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4079000000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xb4    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4079000000000000 4645744490609377280    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40768000, 0x0, 0x0}, v2_double = {0x4076800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x76, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40768000, 0x0, 0x0}, v2_int64 = {0x4076800000000000, 0x0}, uint128 = 0x4076800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 360. The result is 360. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `00 00 b4 43`. The lowest byte stands first. Reading does not change them. As a float that is 360.

#### Step 68 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145      * r8  0x4076800000000000 4645040803167600640  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4079000000000000 4645744490609377280    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40768000, 0x0, 0x0}, v2_double = {0x4076800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x76, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4076, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40768000, 0x0, 0x0}, v2_int64 = {0x4076800000000000, 0x0}, uint128 = 0x4076800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4076800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4076800000000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4076800000000000 4645040803167600640  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb035     140697859502133        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4079000000000000 4645744490609377280    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40640000, 0x0, 0x0}, v2_double = {0x4064000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x64, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40640000, 0x0, 0x0}, v2_int64 = {0x4064000000000000, 0x0}, uint128 = 0x4064000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float 160. The result is 160. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `00 00 20 43`. The lowest byte stands first. Reading does not change them. As a float that is 160.

#### Step 70 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4076800000000000 4645040803167600640  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb035     140697859502133      * r9  0x4064000000000000 4639833516098453504    eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4079000000000000 4645744490609377280    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4069000000000000
0x5ffe70:    0x4079000000000000    0x405e000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40640000, 0x0, 0x0}, v2_double = {0x4064000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x64, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4064, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40640000, 0x0, 0x0}, v2_int64 = {0x4064000000000000, 0x0}, uint128 = 0x4064000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4064000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4064000000000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb035     140697859502133      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x1f12, 0xef31, 0xf79f, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1f12, 0xef31, 0xf79f, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef311f12, 0x3e39f79f, 0x0, 0x0}, v2_double = {0x3e39f79fef311f12, 0x0}, v16_int8 = {0x12, 0x1f, 0x31, 0xef, 0x9f, 0xf7, 0x39, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1f12, 0xef31, 0xf79f, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef311f12, 0x3e39f79f, 0x0, 0x0}, v2_int64 = {0x3e39f79fef311f12, 0x0}, uint128 = 0x3e39f79fef311f12}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xe295f660, 0x3e317157, 0x0, 0x0}, v2_double = {0x3e317157e295f660, 0x0}, v16_int8 = {0x60, 0xf6, 0x95, 0xe2, 0x57, 0x71, 0x31, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xe295f660, 0x3e317157, 0x0, 0x0}, v2_int64 = {0x3e317157e295f660, 0x0}, uint128 = 0x3e317157e295f660}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x22`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x4079000000000000` and is now `0x10000`. `r8` was `0x4076800000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4064000000000000` and is now `0x2042`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb035`. The processor calculates 0x7ff6c5efb035 + 4 = 0x7ff6c5efb039 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb035` and is now `0x7ff6c5efb039`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb039`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb039 − 0x7ff6c5efb041 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de145c     <main.main_Next>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 77 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 78 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb039
0x7ff6c5efb039 <Depths+16>:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb039
0x7ff6c5efb039 <Depths+16>:    0x00    0x00    0x48    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44480000, 0x0, 0x0, 0x0}, v2_double = {0x44480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44480000, 0x0, 0x0, 0x0}, v2_int64 = {0x44480000, 0x0}, uint128 = 0x44480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb039`. That is the address: `0x7ff6c5efb039`. That is the place that we call `Depths+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 800. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb039` (`Depths+16`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 79 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43aa0000, 0x0, 0x0, 0x0}, v2_double = {0x43aa0000, 0x0}, v16_int8 = {0x0, 0x0, 0xaa, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43aa0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43aa0000, 0x0}, uint128 = 0x43aa0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_double = {0x3ecccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3ecccccd, 0x0}, uint128 = 0x3ecccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 340. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xb4    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xaa    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43aa0000, 0x0, 0x0, 0x0}, v2_double = {0x43aa0000, 0x0}, v16_int8 = {0x0, 0x0, 0xaa, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43aa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43aa0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43aa0000, 0x0}, uint128 = 0x43aa0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 340.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 b4 43` and are now `00 00 aa 43`. The lowest byte stands first. As a float that is 340.

#### Step 81 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x20    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x34    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 180.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 20 43` and are now `00 00 34 43`. The lowest byte stands first. As a float that is 180.

#### Step 82 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb039
0x7ff6c5efb039 <Depths+16>:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb039
0x7ff6c5efb039 <Depths+16>:    0x00    0x00    0x48    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb039`. That is the address: `0x7ff6c5efb039`. That is the place that we call `Depths+16`. It makes a double (8 bytes) from the float 800. The result is 800. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb039` (`Depths+16`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 84 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4089000000000000 4650248090236747776    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4089000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4089000000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xaa    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4089000000000000 4650248090236747776    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xaa    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40754000, 0x0, 0x0}, v2_double = {0x4075400000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x75, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40754000, 0x0, 0x0}, v2_int64 = {0x4075400000000000, 0x0}, uint128 = 0x4075400000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 340. The result is 340. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `00 00 aa 43`. The lowest byte stands first. Reading does not change them. As a float that is 340.

#### Step 86 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145      * r8  0x4075400000000000 4644688959446712320  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4089000000000000 4650248090236747776    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40754000, 0x0, 0x0}, v2_double = {0x4075400000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x75, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x4000, 0x4075, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40754000, 0x0, 0x0}, v2_int64 = {0x4075400000000000, 0x0}, uint128 = 0x4075400000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4075400000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4075400000000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4075400000000000 4644688959446712320  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb039     140697859502137        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4089000000000000 4650248090236747776    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x34    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float 180. The result is 180. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 88 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4075400000000000 4644688959446712320  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb039     140697859502137      * r9  0x4066800000000000 4640537203540230144    eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4089000000000000 4650248090236747776    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4079000000000000
0x5ffe70:    0x4076800000000000    0x4064000000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4066800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4066800000000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb039     140697859502137      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5fde, 0xe412, 0xfc97, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5fde, 0xe412, 0xfc97, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xe4125fde, 0x3e34fc97, 0x0, 0x0}, v2_double = {0x3e34fc97e4125fde, 0x0}, v16_int8 = {0xde, 0x5f, 0x12, 0xe4, 0x97, 0xfc, 0x34, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5fde, 0xe412, 0xfc97, 0x3e34, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xe4125fde, 0x3e34fc97, 0x0, 0x0}, v2_int64 = {0x3e34fc97e4125fde, 0x0}, uint128 = 0x3e34fc97e4125fde}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x22`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x4089000000000000` and is now `0x10000`. `r8` was `0x4075400000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4066800000000000` and is now `0x2042`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb039`. The processor calculates 0x7ff6c5efb039 + 4 = 0x7ff6c5efb03d and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb039` and is now `0x7ff6c5efb03d`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x22` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb03d`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb03d − 0x7ff6c5efb041 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de145c     <main.main_Next>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 115, line 67: `movss xmm0, [To_The_Right]`

*load the way to the right*

```text
(gdb) x/i $rip
=> 0x7ff6c5de145c <main.main_Next>:    movss  xmm0,DWORD PTR [rip+0x119bbd]        # 0x7ff6c5efb021 <To_The_Right>
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1464     <main.main_Next+8>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb021
0x7ff6c5efb021 <To_The_Right>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb021`. That is the place that we call `To_The_Right`. It copies one float, 4 bytes, from the memory at `[To_The_Right]` into `xmm0`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de145c` and is now `0x7ff6c5de1464`. The instruction is 8 bytes long (`f3 0f 10 05 bd 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb021` (`To_The_Right`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 95 of 115, line 68: `movss xmm1, [Up]`

*load the way to the top*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1464 <main.main_Next+8>:    movss  xmm1,DWORD PTR [rip+0x119bb9]        # 0x7ff6c5efb025 <Up>
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de146c     <main.main_Next+16>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb025
0x7ff6c5efb025 <Up>:    0x00    0x00    0x48    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5efb025`. That is the place that we call `Up`. It copies one float, 4 bytes, from the memory at `[Up]` into `xmm1`. The number is 50. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de1464` and is now `0x7ff6c5de146c`. The instruction is 8 bytes long (`f3 0f 10 0d b9 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb025` (`Up`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 96 of 115, line 69: `movss xmm2, [rbx]`

*load the way to the front*

```text
(gdb) x/i $rip
=> 0x7ff6c5de146c <main.main_Next+16>:    movss  xmm2,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb03d
0x7ff6c5efb03d <Depths+20>:    0x00    0x50    0xc3    0x47
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1470     <main.main_Next+20>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb03d
0x7ff6c5efb03d <Depths+20>:    0x00    0x50    0xc3    0x47
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47c35000, 0x0, 0x0, 0x0}, v2_double = {0x47c35000, 0x0}, v16_int8 = {0x0, 0x50, 0xc3, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x5000, 0x47c3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47c35000, 0x0, 0x0, 0x0}, v2_int64 = {0x47c35000, 0x0}, uint128 = 0x47c35000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb03d`. That is the address: `0x7ff6c5efb03d`. That is the place that we call `Depths+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm2`. The number is 100000. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6c5de146c` and is now `0x7ff6c5de1470`. The instruction is 4 bytes long (`f3 0f 10 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb03d` (`Depths+20`): `00 50 c3 47`. The lowest byte stands first. Reading does not change them. As a float that is 100000.

#### Step 97 of 115, line 70: `call To_Screen`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1470 <main.main_Next+20>:    call   0x7ff6c5de4653 <To_Screen>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1475     <main.main_Next+25>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a0147b, 0x0, 0x0, 0x0}, v2_double = {0x43a0147b, 0x0}, v16_int8 = {0x7b, 0x14, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a0147b, 0x0, 0x0, 0x0}, v2_int64 = {0x43a0147b, 0x0}, uint128 = 0x43a0147b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b51b717, 0x0, 0x0, 0x0}, v2_double = {0x3b51b717, 0x0}, v16_int8 = {0x17, 0xb7, 0x51, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0xb717, 0x3b51, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b51b717, 0x0, 0x0, 0x0}, v2_int64 = {0x3b51b717, 0x0}, uint128 = 0x3b51b717}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
```

- **What:** It calls a function that we did not write: `To_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 320.16. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6c5de1470` and is now `0x7ff6c5de1475`. The instruction is 5 bytes long (`e8 de 31 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 98 of 115, line 71: `movss [Found_X], xmm0`

*keep X*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1475 <main.main_Next+25>:    movss  DWORD PTR [rip+0x16ebb3],xmm0        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x00    0x00    0xaa    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de147d     <main.main_Next+33>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x7b    0x14    0xa0    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a0147b, 0x0, 0x0, 0x0}, v2_double = {0x43a0147b, 0x0}, v16_int8 = {0x7b, 0x14, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x147b, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a0147b, 0x0, 0x0, 0x0}, v2_int64 = {0x43a0147b, 0x0}, uint128 = 0x43a0147b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Found_X]`. The number is 320.16.
- **Registers:**  `rip` was `0x7ff6c5de1475` and is now `0x7ff6c5de147d`. The instruction is 8 bytes long (`f3 0f 11 05 b3 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50030` were `00 00 aa 43` and are now `7b 14 a0 43`. The lowest byte stands first. As a float that is 320.16.

#### Step 99 of 115, line 72: `movss [Found_Y], xmm1`

*keep Y*

```text
(gdb) x/i $rip
=> 0x7ff6c5de147d <main.main_Next+33>:    movss  DWORD PTR [rip+0x16ebaf],xmm1        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1485     <main.main_Next+41>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x0a    0xd7    0x47    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4347d70a, 0x0, 0x0, 0x0}, v2_double = {0x4347d70a, 0x0}, v16_int8 = {0xa, 0xd7, 0x47, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xd70a, 0x4347, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4347d70a, 0x0, 0x0, 0x0}, v2_int64 = {0x4347d70a, 0x0}, uint128 = 0x4347d70a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Found_Y]`. The number is 199.84.
- **Registers:**  `rip` was `0x7ff6c5de147d` and is now `0x7ff6c5de1485`. The instruction is 8 bytes long (`f3 0f 11 0d af eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6c5f50034` were `00 00 34 43` and are now `0a d7 47 43`. The lowest byte stands first. As a float that is 199.84.

#### Step 100 of 115, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1485 <main.main_Next+41>:    lea    rcx,[rip+0x119b74]        # 0x7ff6c5efb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de148c     <main.main_Next+48>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6c5efb000`. `rip` was `0x7ff6c5de1485` and is now `0x7ff6c5de148c`. The instruction is 7 bytes long (`48 8d 0d 74 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 115, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de148c <main.main_Next+48>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6c5efb03d
0x7ff6c5efb03d <Depths+20>:    0x00    0x50    0xc3    0x47
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1490     <main.main_Next+52>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5efb03d
0x7ff6c5efb03d <Depths+20>:    0x00    0x50    0xc3    0x47
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40f86a00, 0x0, 0x0}, v2_double = {0x40f86a0000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x6a, 0xf8, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40f86a00, 0x0, 0x0}, v2_int64 = {0x40f86a0000000000, 0x0}, uint128 = 0x40f86a0000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6c5efb03d`. That is the address: `0x7ff6c5efb03d`. That is the place that we call `Depths+20`. It makes a double (8 bytes) from the float 100000. The result is 100000. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de148c` and is now `0x7ff6c5de1490`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5efb03d` (`Depths+20`): `00 50 c3 47`. The lowest byte stands first. Reading does not change them. As a float that is 100000.

#### Step 102 of 115, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1490 <main.main_Next+52>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de1495     <main.main_Next+57>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x40f86a0000000000 4681608360884174848    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40f86a00, 0x0, 0x0}, v2_double = {0x40f86a0000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x6a, 0xf8, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6a00, 0x40f8, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40f86a00, 0x0, 0x0}, v2_int64 = {0x40f86a0000000000, 0x0}, uint128 = 0x40f86a0000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x40f86a0000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x40f86a0000000000`. `rip` was `0x7ff6c5de1490` and is now `0x7ff6c5de1495`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 115, line 76: `cvtss2sd xmm2, [Found_X]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de1495 <main.main_Next+57>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb93]        # 0x7ff6c5f50030 <Found_X>
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x7b    0x14    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de149d     <main.main_Next+65>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x40f86a0000000000 4681608360884174848    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50030
0x7ff6c5f50030 <Found_X>:    0x7b    0x14    0xa0    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_double = {0x4074028f60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x8f, 0x2, 0x74, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_int64 = {0x4074028f60000000, 0x0}, uint128 = 0x4074028f60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50030`. It makes a double (8 bytes) from the float 320.16. The result is 320.1600037. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de1495` and is now `0x7ff6c5de149d`. The instruction is 8 bytes long (`f3 0f 5a 15 93 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50030`: `7b 14 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.16.

#### Step 104 of 115, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de149d <main.main_Next+65>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145      * r8  0x4074028f60000000 4644339930540015616  * rip    0x7ff6c5de14a2     <main.main_Next+70>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x40f86a0000000000 4681608360884174848    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_double = {0x4074028f60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x8f, 0x2, 0x74, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0x28f, 0x4074, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x4074028f, 0x0, 0x0}, v2_int64 = {0x4074028f60000000, 0x0}, uint128 = 0x4074028f60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4074028f60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4074028f60000000`. `rip` was `0x7ff6c5de149d` and is now `0x7ff6c5de14a2`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 115, line 78: `cvtss2sd xmm3, [Found_Y]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14a2 <main.main_Next+70>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb8a]        # 0x7ff6c5f50034 <Found_Y>
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x0a    0xd7    0x47    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4074028f60000000 4644339930540015616  * rip    0x7ff6c5de14aa     <main.main_Next+78>
  rbx 0x7ff6c5efb03d     140697859502141        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x40f86a0000000000 4681608360884174848    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6c5f50034
0x7ff6c5f50034 <Found_Y>:    0x0a    0xd7    0x47    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_double = {0x4068fae140000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0xe1, 0xfa, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_int64 = {0x4068fae140000000, 0x0}, uint128 = 0x4068fae140000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6c5f50034`. It makes a double (8 bytes) from the float 199.84. The result is 199.8399963. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6c5de14a2` and is now `0x7ff6c5de14aa`. The instruction is 8 bytes long (`f3 0f 5a 1d 8a eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6c5f50034`: `0a d7 47 43`. The lowest byte stands first. Reading does not change them. As a float that is 199.84.

#### Step 106 of 115, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14aa <main.main_Next+78>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x4074028f60000000 4644339930540015616  * rip    0x7ff6c5de14af     <main.main_Next+83>
  rbx 0x7ff6c5efb03d     140697859502141      * r9  0x4068fae140000000 4641235261353623552    eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6c5efb000     140697859502080        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x40f86a0000000000 4681608360884174848    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4089000000000000
0x5ffe70:    0x4075400000000000    0x4066800000000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_double = {0x4068fae140000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0xe1, 0xfa, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4000, 0xfae1, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x4068fae1, 0x0, 0x0}, v2_int64 = {0x4068fae140000000, 0x0}, uint128 = 0x4068fae140000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4068fae140000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4068fae140000000`. `rip` was `0x7ff6c5de14aa` and is now `0x7ff6c5de14af`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 115, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14af <main.main_Next+83>:    call   0x7ff6c5ef9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x23               35                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b4     <main.main_Next+88>
  rbx 0x7ff6c5efb03d     140697859502141      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf0b6, 0xde04, 0xc777, 0x3f36, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf0b6, 0xde04, 0xc777, 0x3f36, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde04f0b6, 0x3f36c777, 0x0, 0x0}, v2_double = {0x3f36c777de04f0b6, 0x0}, v16_int8 = {0xb6, 0xf0, 0x4, 0xde, 0x77, 0xc7, 0x36, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf0b6, 0xde04, 0xc777, 0x3f36, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde04f0b6, 0x3f36c777, 0x0, 0x0}, v2_int64 = {0x3f36c777de04f0b6, 0x0}, uint128 = 0x3f36c777de04f0b6}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf4ea, 0x601c, 0xc755, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf4ea, 0x601c, 0xc755, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x601cf4ea, 0xbf36c755, 0x0, 0x0}, v2_double = {0xbf36c755601cf4ea, 0x0}, v16_int8 = {0xea, 0xf4, 0x1c, 0x60, 0x55, 0xc7, 0x36, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf4ea, 0x601c, 0xc755, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x601cf4ea, 0xbf36c755, 0x0, 0x0}, v2_int64 = {0xbf36c755601cf4ea, 0x0}, uint128 = 0xbf36c755601cf4ea}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6572, 0x8d29, 0x29f, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6572, 0x8d29, 0x29f, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x8d296572, 0x3fd0029f, 0x0, 0x0}, v2_double = {0x3fd0029f8d296572, 0x0}, v16_int8 = {0x72, 0x65, 0x29, 0x8d, 0x9f, 0x2, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6572, 0x8d29, 0x29f, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x8d296572, 0x3fd0029f, 0x0, 0x0}, v2_int64 = {0x3fd0029f8d296572, 0x0}, uint128 = 0x3fd0029f8d296572}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x36c0, 0x898d, 0xd35f, 0x3d5c, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x36c0, 0x898d, 0xd35f, 0x3d5c, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x898d36c0, 0x3d5cd35f, 0x0, 0x0}, v2_double = {0x3d5cd35f898d36c0, 0x0}, v16_int8 = {0xc0, 0x36, 0x8d, 0x89, 0x5f, 0xd3, 0x5c, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x36c0, 0x898d, 0xd35f, 0x3d5c, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x898d36c0, 0x3d5cd35f, 0x0, 0x0}, v2_int64 = {0x3d5cd35f898d36c0, 0x0}, uint128 = 0x3d5cd35f898d36c0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xe20, 0x6cad, 0xc766, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe20, 0x6cad, 0xc766, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x6cad0e20, 0xbf36c766, 0x0, 0x0}, v2_double = {0xbf36c7666cad0e20, 0x0}, v16_int8 = {0x20, 0xe, 0xad, 0x6c, 0x66, 0xc7, 0x36, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe20, 0x6cad, 0xc766, 0xbf36, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x6cad0e20, 0xbf36c766, 0x0, 0x0}, v2_int64 = {0xbf36c7666cad0e20, 0x0}, uint128 = 0xbf36c7666cad0e20}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 35 (in hex `0x23`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x23`. `rcx` was `0x7ff6c5efb000` and is now `0x5ffdb0`. `rdx` was `0x40f86a0000000000` and is now `0x10000`. `r8` was `0x4074028f60000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4068fae140000000` and is now `0x2042`. `rip` was `0x7ff6c5de14af` and is now `0x7ff6c5de14b4`. The instruction is 5 bytes long (`e8 1c 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 115, line 81: `add rbx, 4`

*go to the next depth*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b4 <main.main_Next+88>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14b8     <main.main_Next+92>
* rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff6c5efb03d`. The processor calculates 0x7ff6c5efb03d + 4 = 0x7ff6c5efb041 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6c5efb03d` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b4` and is now `0x7ff6c5de14b8`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 115, line 82: `lea rax, [Depths_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14b8 <main.main_Next+92>:    lea    rax,[rip+0x119b82]        # 0x7ff6c5efb041 <Depths_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14bf     <main.main_Next+99>
  rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6c5efb041` goes into `rax`. This is the address of `Depths+24`.
- **Registers:**  `rax` was `0x23` and is now `0x7ff6c5efb041`. `rip` was `0x7ff6c5de14b8` and is now `0x7ff6c5de14bf`. The instruction is 7 bytes long (`48 8d 05 82 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 115, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14bf <main.main_Next+99>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c2     <main.main_Next+102>
  rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6c5efb041`, with `rax`, which holds `0x7ff6c5efb041`. Secretly it subtracts: 0x7ff6c5efb041 − 0x7ff6c5efb041 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6c5de14bf` and is now `0x7ff6c5de14c2`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 115, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c2 <main.main_Next+102>:    jb     0x7ff6c5de145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6c5efb041     140697859502145        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c4     <main.main_Pop_Regi…
  rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6c5de14c2` and is now `0x7ff6c5de14c4`. The instruction is 2 bytes long (`72 98`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 115, line 86: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c4 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14c6     <main.main_Pop_Regi…
  rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x40f86a0000000000
0x5ffe70:    0x4074028f60000000    0x4068fae140000000
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xc5efb041` (with a sign that is -974147519).
- **Registers:**  `rax` was `0x7ff6c5efb041` and is now `0x0`. `rip` was `0x7ff6c5de14c4` and is now `0x7ff6c5de14c6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 115, line 87: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14c6 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14ca     <main.main_Pop_Regi…
  rbx 0x7ff6c5efb041     140697859502145        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6c6173490    0x00007ff6c5de10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ef8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff6c5de14c6` and is now `0x7ff6c5de14ca`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 114 of 115, line 88: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14ca <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de14cb     <main.main_Pop_Regi…
* rbx 0x7ff6c6173490     140697862091920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6c5de10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6c5ef8100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6c6173490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff6c5efb041` and is now `0x7ff6c6173490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6c5de14ca` and is now `0x7ff6c5de14cb`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 17 c6 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 115 of 115, line 89: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6c5de14cb <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6c5de10c9     <__tmainCRTStartup+…
  rbx 0x7ff6c6173490     140697862091920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x768a60           7768672                es     0x2b               43
  rbp 0x7ff6c6173498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7685f0           7767536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6c5ef8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6c5de10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6c5de14cb` and is now `0x7ff6c5de10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 de c5 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `cube.asm`: the source code

```nasm
;
; FILE: cube.asm
;
; DESCRIPTION:
; A cube, seen from an eye that walks around it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Cube", 0                                           ; title of the window
Cube_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
Cube_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
Turn_Speed:
  dd        30.0                                                ; degrees in one second
Away:
  dd        -220.0                                              ; the eye is behind the middle
High:
  dd        90.0                                                ; height of the eye
Down:
  dd        -20.0                                               ; it looks down a little

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rcx  address of the corners
; @param   rdx  address of the edges
; @param   r8d  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corners
  mov       r12, rdx                                            ; keep the edges
  mov       r13d, r8d                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rcx, [rbx+rax]                                      ; address of the first corner
  lea       rdx, [rbx+r10]                                      ; address of the second corner
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks around a cube.
;
; @details The cube never moves. Only the eye does.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Down]                                         ; load the tilt
  mov       [Eye_Tilt], eax                                     ; the eye looks down
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Step]                                        ; load the time of the picture
  mulss     xmm0, [Turn_Speed]                                  ; degrees in this time
  addss     xmm0, [Eye_Angle]                                   ; add the old angle
  movss     [Eye_Angle], xmm0                                   ; store it
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye], xmm0                                         ; X of the eye
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Away]                                        ; so far from the middle
  movss     [Eye+4], xmm0                                       ; Y of the eye
  call      Set_View                                            ; make the three arrows
  lea       rcx, [Cube_Corners]                                 ; load the corners
  lea       rdx, [Cube_Edges]                                   ; load the edges
  mov       r8d, 12                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`       | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`         | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Cosine`               | `Cosine` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Edge`            | `Draw_Edge` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                  | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`            | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Tilt`             | `Eye_Tilt` is not in this file. The linker finds it in a library. |
| 22       | `extern Next_Picture`         | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`          | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Set_View`             | `Set_View` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`         | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Sine`                 | `Sine` is not in this file. The linker finds it in another file. |
| 27       | `extern Step`                 | `Step` is not in this file. The linker finds it in a library. |
| 29       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                      | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Cube", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Cube_Corners:`               | A name for the memory that follows. In the code, `Cube_Corners` is the address of its first byte, and `[Cube_Corners]` is what lies there. |
| 39       | `dd -50.0, -50.0, -50.0`      | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 40       | `dd 50.0, -50.0, -50.0`       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 41       | `dd 50.0, 50.0, -50.0`        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 42       | `dd -50.0, 50.0, -50.0`       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 43       | `dd -50.0, -50.0, 50.0`       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 44       | `dd 50.0, -50.0, 50.0`        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 45       | `dd 50.0, 50.0, 50.0`         | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 46       | `dd -50.0, 50.0, 50.0`        | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `Cube_Edges:`                 | A name for the memory that follows. In the code, `Cube_Edges` is the address of its first byte, and `[Cube_Edges]` is what lies there. |
| 48       | `db 0, 1, 1, 2, 2, 3, 3, 0`   | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 49       | `db 4, 5, 5, 6, 6, 7, 7, 4`   | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 50       | `db 0, 4, 1, 5, 2, 6, 3, 7`   | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 51       | `Turn_Speed:`                 | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 52       | `dd 30.0`                     | It writes a number into memory. `dd` means 4 bytes for each number. |
| 53       | `Away:`                       | A name for the memory that follows. In the code, `Away` is the address of its first byte, and `[Away]` is what lies there. |
| 54       | `dd -220.0`                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 55       | `High:`                       | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 56       | `dd 90.0`                     | It writes a number into memory. `dd` means 4 bytes for each number. |
| 57       | `Down:`                       | A name for the memory that follows. In the code, `Down` is the address of its first byte, and `[Down]` is what lies there. |
| 58       | `dd -20.0`                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 64       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 76       | `Draw_Edges:`                 | The function `Draw_Edges` begins here. What it does: Draws a body made of edges. |
| 77       | `.Draw_Edges_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Push_Registers`. |
| 78       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r12`                    | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r13`                    | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `sub rsp, 32`                 | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `mov rbx, rcx`                | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 83       | `mov r12, rdx`                | It copies the number in `rdx` into `r12`. `rdx` keeps its number, the old number in `r12` is gone. No flag changes. |
| 84       | `mov r13d, r8d`               | It copies the number in `r8d` into `r13d`. `r8d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 85       | `.Draw_Edges_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Next`. |
| 86       | `movzx eax, byte [r12]`       | It copies the number in memory at the address in `r12` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 87       | `imul eax, eax, 12`           | It multiplies the number in `eax` by 12 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `movzx r10d, byte [r12+1]`    | It copies the number in memory at the address in `r12` plus 1 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 89       | `imul r10d, r10d, 12`         | It multiplies the number in `r10d` by 12 and puts the product into `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. CF and OF become 1 if the product does not fit. |
| 90       | `lea rcx, [rbx+rax]`          | It works out the address in `rbx` plus `rax` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `lea rdx, [rbx+r10]`          | It works out the address in `rbx` plus `r10` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `mov r8d, GREEN`              | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 93       | `call Draw_Edge`              | It calls the function `Draw_Edge`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edge`. When `Draw_Edge` is done, its `ret` comes back to the next line. What `Draw_Edge` does: Draws a line between two places. |
| 94       | `add r12, 2`                  | It adds the number 2 to `r12` (8 bytes). The sum stays in `r12`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 95       | `dec r13d`                    | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 96       | `jnz .Draw_Edges_Next`        | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_Edges_Next`. If no, it simply goes on with the next line. |
| 97       | `.Draw_Edges_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Edges_Pop_Registers`. |
| 98       | `add rsp, 32`                 | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 99       | `pop r13`                     | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `pop r12`                     | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 102      | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 112      | `main:`                       | The function `main` begins here. What it does: Walks around a cube. |
| 113      | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 114      | `sub rsp, 56`                 | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 115      | `lea rcx, [Title]`            | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 116      | `call Open_Screen`            | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 117      | `mov eax, [High]`             | It goes to the memory at the place that is called `High`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 118      | `mov [Eye+8], eax`            | It copies the number in `eax` into the memory at the address of `Eye` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 119      | `mov eax, [Down]`             | It goes to the memory at the place that is called `Down`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 120      | `mov [Eye_Tilt], eax`         | It copies the number in `eax` into the memory at the place that is called `Eye_Tilt` (4 bytes). The old number there is gone. No flag changes. |
| 121      | `.main_Next:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 122      | `call Next_Picture`           | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 123      | `test eax, eax`               | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 124      | `jz .main_Close`              | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 125      | `movss xmm0, [Step]`          | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 126      | `mulss xmm0, [Turn_Speed]`    | It multiplies `xmm0` by the number in memory at the place that is called `Turn_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 127      | `addss xmm0, [Eye_Angle]`     | It adds the number in memory at the place that is called `Eye_Angle` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 128      | `movss [Eye_Angle], xmm0`     | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 129      | `call Cosine`                 | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 130      | `mulss xmm0, [Away]`          | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 131      | `movss [Eye], xmm0`           | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 132      | `movss xmm0, [Eye_Angle]`     | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 133      | `call Sine`                   | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 134      | `mulss xmm0, [Away]`          | It multiplies `xmm0` by the number in memory at the place that is called `Away`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `movss [Eye+4], xmm0`         | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 136      | `call Set_View`               | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 137      | `lea rcx, [Cube_Corners]`     | It works out the address of `Cube_Corners` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 138      | `lea rdx, [Cube_Edges]`       | It works out the address of `Cube_Edges` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 139      | `mov r8d, 12`                 | It puts the number 12 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 140      | `call Draw_Edges`             | It calls the function `Draw_Edges`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Edges`. When `Draw_Edges` is done, its `ret` comes back to the next line. What `Draw_Edges` does: Draws a body made of edges. |
| 141      | `call Show_Picture`           | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 142      | `jmp .main_Next`              | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 143      | `.main_Close:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 144      | `call Close_Screen`           | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 145      | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 146      | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 147      | `add rsp, 56`                 | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 148      | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `cube` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK075
PS> ..\engine\build.ps1 cube
Built: cube.exe
PS> gdb -q .\cube.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff70eaa149a in main ()
(gdb) x/i $rip
=> 0x7ff70eaa149a <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 75 cube
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 341, line 114: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff70eaa149a <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee335d0     140699083421136        r8  0xff9f0            1047024              * rip    0x7ff70eaa149e     <main+4>
  rbx 0x7ff70ee33490     140699083420816        r9  0xf9e38            1023544                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdb7fc90e0a5f     241341880470111        cs     0x33               51
  rdx 0xf8ce0            1019104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff70eaa149a` and is now `0x7ff70eaa149e`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 341, line 115: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff70eaa149e <main+4>:    lea    rcx,[rip+0x119b5b]        # 0x7ff70ebbb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff70ee335d0     140699083421136        r8  0xff9f0            1047024              * rip    0x7ff70eaa14a5     <main+11>
  rbx 0x7ff70ee33490     140699083420816        r9  0xf9e38            1023544                eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb000     140699080830976        r10 0xdb7fc90e0a5f     241341880470111        cs     0x33               51
  rdx 0xf8ce0            1019104                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff70ebbb000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff70ebbb000`. `rip` was `0x7ff70eaa149e` and is now `0x7ff70eaa14a5`. The instruction is 7 bytes long (`48 8d 0d 5b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 341, line 116: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14a5 <main+11>:    call   0x7ff70eaa37e0 <Open_Screen>
(gdb) nexti
[New Thread 12528.0x3db0]
[New Thread 12528.0x5fe8]
[New Thread 12528.0x1bf4]
[New Thread 12528.0x1854]
[Thread 12528.0x1854 exited with code 0]
[New Thread 12528.0x65e0]
[Thread 12528.0x65e0 exited with code 0]
[New Thread 12528.0x5048]
[New Thread 12528.0x5540]
[Thread 12528.0x5048 exited with code 0]
[Thread 12528.0x5540 exited with code 0]
[New Thread 12528.0x397c]
[New Thread 12528.0x4120]
[New Thread 12528.0x616c]
[New Thread 12528.0x5bbc]
[New Thread 12528.0x6360]
[Thread 12528.0x6360 exited with code 0]
[New Thread 12528.0x67a0]
[New Thread 12528.0x18f8]
[New Thread 12528.0x5b4c]
[New Thread 12528.0x4c24]
[New Thread 12528.0x5d20]
[New Thread 12528.0x18d8]
[New Thread 12528.0x60b4]
[New Thread 12528.0x2f60]
[New Thread 12528.0x3ce8]
[New Thread 12528.0x5e08]
[New Thread 12528.0x2038]
[New Thread 12528.0x5a0c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff70eaa14aa     <main+16>
  rbx 0x7ff70ee33490     140699083420816      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v8_half = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v4_float = {0x330035, 0x70002d, 0x6f0072, 0x65006a}, v2_double = {0x70002d00330035, 0x65006a006f0072}, v16_int8 = {0x35, 0x0, 0x33, 0x0, 0x2d, 0x0, 0x70, 0x0, 0x72, 0x0, 0x6f, 0x0, 0x6a, 0x0, 0x65, 0x0}, v8_int16 = {0x35, 0x33, 0x2d, 0x70, 0x72, 0x6f, 0x6a, 0x65}, v4_int32 = {0x330035, 0x70002d, 0x6f0072, 0x65006a}, v2_int64 = {0x70002d00330035, 0x65006a006f0072}, uint128 = 0x65006a006f00720070002d00330035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff70ee335d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff70ebbb000` and is now `0x3c`. `rdx` was `0xf8ce0` and is now `0x71c18690`. `r8` was `0xff9f0` and is now `0xe3830d20`. `r9` was `0xf9e38` and is now `0xbeeb8da01859f727`. `r10` was `0xdb7fc90e0a5f` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff70eaa14a5` and is now `0x7ff70eaa14aa`. The instruction is 5 bytes long (`e8 36 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 341, line 117: `mov eax, [High]`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14aa <main+16>:    mov    eax,DWORD PTR [rip+0x119bd5]        # 0x7ff70ebbb085 <High>
(gdb) x/4xb 0x7ff70ebbb085
0x7ff70ebbb085 <High>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r8  0xe3830d20         3817016608           * rip    0x7ff70eaa14b0     <main+22>
  rbx 0x7ff70ee33490     140699083420816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70ebbb085
0x7ff70ebbb085 <High>:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70ebbb085`. That is the place that we call `High`. It copies 4 bytes from the memory at `[High]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0xfb32555e`. That old number is gone now. The memory at `[High]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x42b40000`. `rip` was `0x7ff70eaa14aa` and is now `0x7ff70eaa14b0`. The instruction is 6 bytes long (`8b 05 d5 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb085` (`High`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 5 of 341, line 118: `mov [Eye+8], eax`

*the eye is there*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14b0 <main+22>:    mov    DWORD PTR [rip+0x324e3e],eax        # 0x7ff70edc62f4 <Eye+8>
(gdb) x/4xb 0x7ff70edc62f4
0x7ff70edc62f4 <Eye+8>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r8  0xe3830d20         3817016608           * rip    0x7ff70eaa14b6     <main+28>
  rbx 0x7ff70ee33490     140699083420816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62f4
0x7ff70edc62f4 <Eye+8>:    0x00    0x00    0xb4    0x42
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62f4`. It copies 4 bytes from `eax` into the memory at `[Eye+8]`. The number is `0x42b40000`. Before, the memory at `[Eye+8]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff70eaa14b0` and is now `0x7ff70eaa14b6`. The instruction is 6 bytes long (`89 05 3e 4e 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff70edc62f4` were `00 00 00 00` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 6 of 341, line 119: `mov eax, [Down]`

*load the tilt*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14b6 <main+28>:    mov    eax,DWORD PTR [rip+0x119bcd]        # 0x7ff70ebbb089 <Down>
(gdb) x/4xb 0x7ff70ebbb089
0x7ff70ebbb089 <Down>:    0x00    0x00    0xa0    0xc1
(gdb) stepi
(gdb) info registers
* rax 0xc1a00000         3248488448             r8  0xe3830d20         3817016608           * rip    0x7ff70eaa14bc     <main+34>
  rbx 0x7ff70ee33490     140699083420816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70ebbb089
0x7ff70ebbb089 <Down>:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70ebbb089`. That is the place that we call `Down`. It copies 4 bytes from the memory at `[Down]` into `eax`. The number is `0xc1a00000`. Before, `eax` held `0x42b40000`. That old number is gone now. The memory at `[Down]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x42b40000` and is now `0xc1a00000`. `rip` was `0x7ff70eaa14b6` and is now `0x7ff70eaa14bc`. The instruction is 6 bytes long (`8b 05 cd 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb089` (`Down`): `00 00 a0 c1`. The lowest byte stands first. Reading does not change them. As a number that is `0xc1a00000`.

#### Step 7 of 341, line 120: `mov [Eye_Tilt], eax`

*the eye looks down*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14bc <main+34>:    mov    DWORD PTR [rip+0x324e3a],eax        # 0x7ff70edc62fc <Eye_Tilt>
(gdb) x/4xb 0x7ff70edc62fc
0x7ff70edc62fc <Eye_Tilt>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc1a00000         3248488448             r8  0xe3830d20         3817016608           * rip    0x7ff70eaa14c2     <main.main_Next>
  rbx 0x7ff70ee33490     140699083420816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62fc
0x7ff70edc62fc <Eye_Tilt>:    0x00    0x00    0xa0    0xc1
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62fc`. It copies 4 bytes from `eax` into the memory at `[Eye_Tilt]`. The number is `0xc1a00000`. Before, the memory at `[Eye_Tilt]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff70eaa14bc` and is now `0x7ff70eaa14c2`. The instruction is 6 bytes long (`89 05 3a 4e 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff70edc62fc` were `00 00 00 00` and are now `00 00 a0 c1`. The lowest byte stands first. As a number that is `0xc1a00000`.

#### Step 8 of 341, line 122: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14c2 <main.main_Next>:    call   0x7ff70eaa3805 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffca0           6290592              * rip    0x7ff70eaa14c7     <main.main_Next+5>
  rbx 0x7ff70ee33490     140699083420816      * r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
* rcx 0x4100             16640                * r10 0x1                1                      cs     0x33               51
* rdx 0x4045080          67391616             * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x437f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x437f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437f0000, 0x0, 0x0, 0x0}, v2_double = {0x437f0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7f, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x437f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437f0000, 0x0, 0x0, 0x0}, v2_int64 = {0x437f0000, 0x0}, uint128 = 0x437f0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc1a00000` and is now `0x1`. `rcx` was `0x3c` and is now `0x4100`. `rdx` was `0x71c18690` and is now `0x4045080`. `r8` was `0xe3830d20` and is now `0x5ffca0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff70ee2b098`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff70eaa14c2` and is now `0x7ff70eaa14c7`. The instruction is 5 bytes long (`e8 3e 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 341, line 123: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14c7 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14c9     <main.main_Next+7>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032      * eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff70eaa14c7` and is now `0x7ff70eaa14c9`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 341, line 124: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14c9 <main.main_Next+7>:    je     0x7ff70eaa1542 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14cb     <main.main_Next+9>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff70eaa14c9` and is now `0x7ff70eaa14cb`. The instruction is 2 bytes long (`74 77`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 341, line 125: `movss xmm0, [Step]`

*load the time of the picture*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14cb <main.main_Next+9>:    movss  xmm0,DWORD PTR [rip+0x317b3d]        # 0x7ff70edb9010 <Step>
(gdb) x/4xb 0x7ff70edb9010
0x7ff70edb9010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14d3     <main.main_Next+17>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edb9010
0x7ff70edb9010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edb9010`. It copies one float, 4 bytes, from the memory at `[Step]` into `xmm0`. The number is 0.01666667. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff70eaa14cb` and is now `0x7ff70eaa14d3`. The instruction is 8 bytes long (`f3 0f 10 05 3d 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70edb9010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 12 of 341, line 126: `mulss xmm0, [Turn_Speed]`

*degrees in this time*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14d3 <main.main_Next+17>:    mulss  xmm0,DWORD PTR [rip+0x119ba2]        # 0x7ff70ebbb07d <Turn_Speed>
(gdb) x/4xb 0x7ff70ebbb07d
0x7ff70ebbb07d <Turn_Speed>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14db     <main.main_Next+25>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70ebbb07d
0x7ff70ebbb07d <Turn_Speed>:    0x00    0x00    0xf0    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70ebbb07d`. That is the place that we call `Turn_Speed`. It calculates with the lowest float of each register: 0.01666667 × 30 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff70eaa14d3` and is now `0x7ff70eaa14db`. The instruction is 8 bytes long (`f3 0f 59 05 a2 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb07d` (`Turn_Speed`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 13 of 341, line 127: `addss xmm0, [Eye_Angle]`

*add the old angle*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14db <main.main_Next+25>:    addss  xmm0,DWORD PTR [rip+0x324e15]        # 0x7ff70edc62f8 <Eye_Angle>
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14e3     <main.main_Next+33>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62f8`. It calculates with the lowest float of each register: 0.5 + 0 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff70eaa14db` and is now `0x7ff70eaa14e3`. The instruction is 8 bytes long (`f3 0f 58 05 15 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70edc62f8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 341, line 128: `movss [Eye_Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14e3 <main.main_Next+33>:    movss  DWORD PTR [rip+0x324e0d],xmm0        # 0x7ff70edc62f8 <Eye_Angle>
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14eb     <main.main_Next+41>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62f8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye_Angle]`. The number is 0.5.
- **Registers:**  `rip` was `0x7ff70eaa14e3` and is now `0x7ff70eaa14eb`. The instruction is 8 bytes long (`f3 0f 11 05 0d 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff70edc62f8` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 15 of 341, line 129: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14eb <main.main_Next+41>:    call   0x7ff70eaa16a0 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14f0     <main.main_Next+46>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_double = {0x3f7ffdb9, 0x0}, v16_int8 = {0xb9, 0xfd, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xfdb9, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ffdb9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ffdb9, 0x0}, uint128 = 0x3f7ffdb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f23e123, 0x0, 0x0, 0x0}, v2_double = {0x3f23e123, 0x0}, v16_int8 = {0x23, 0xe1, 0x23, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe123, 0x3f23, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f23e123, 0x0, 0x0, 0x0}, v2_int64 = {0x3f23e123, 0x0}, uint128 = 0x3f23e123}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401c29f8, 0x0, 0x0, 0x0}, v2_double = {0x401c29f8, 0x0}, v16_int8 = {0xf8, 0x29, 0x1c, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x29f8, 0x401c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401c29f8, 0x0, 0x0, 0x0}, v2_int64 = {0x401c29f8, 0x0}, uint128 = 0x401c29f8}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9999653. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff70eaa14eb` and is now `0x7ff70eaa14f0`. The instruction is 5 bytes long (`e8 b0 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 341, line 130: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14f0 <main.main_Next+46>:    mulss  xmm0,DWORD PTR [rip+0x119b89]        # 0x7ff70ebbb081 <Away>
(gdb) x/4xb 0x7ff70ebbb081
0x7ff70ebbb081 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa14f8     <main.main_Next+54>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70ebbb081
0x7ff70ebbb081 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70ebbb081`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.9999653 × -220 = -219.9924. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff70eaa14f0` and is now `0x7ff70eaa14f8`. The instruction is 8 bytes long (`f3 0f 59 05 89 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb081` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 17 of 341, line 131: `movss [Eye], xmm0`

*X of the eye*

```text
(gdb) x/i $rip
=> 0x7ff70eaa14f8 <main.main_Next+54>:    movss  DWORD PTR [rip+0x324dec],xmm0        # 0x7ff70edc62ec <Eye>
(gdb) x/4xb 0x7ff70edc62ec
0x7ff70edc62ec <Eye>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1500     <main.main_Next+62>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62ec
0x7ff70edc62ec <Eye>:    0x0b    0xfe    0x5b    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_double = {0xc35bfe0b, 0x0}, v16_int8 = {0xb, 0xfe, 0x5b, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0xfe0b, 0xc35b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc35bfe0b, 0x0, 0x0, 0x0}, v2_int64 = {0xc35bfe0b, 0x0}, uint128 = 0xc35bfe0b}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is -219.9924.
- **Registers:**  `rip` was `0x7ff70eaa14f8` and is now `0x7ff70eaa1500`. The instruction is 8 bytes long (`f3 0f 11 05 ec 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff70edc62ec` were `00 00 00 00` and are now `0b fe 5b c3`. The lowest byte stands first. As a float that is -219.9924.

#### Step 18 of 341, line 132: `movss xmm0, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1500 <main.main_Next+62>:    movss  xmm0,DWORD PTR [rip+0x324df0]        # 0x7ff70edc62f8 <Eye_Angle>
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1508     <main.main_Next+70>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62f8
0x7ff70edc62f8 <Eye_Angle>:    0x00    0x00    0x00    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm0`. The number is 0.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff70eaa1500` and is now `0x7ff70eaa1508`. The instruction is 8 bytes long (`f3 0f 10 05 f0 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70edc62f8`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 19 of 341, line 133: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1508 <main.main_Next+70>:    call   0x7ff70eaa16aa <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa150d     <main.main_Next+75>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_double = {0x3c0ef9be, 0x0}, v16_int8 = {0xbe, 0xf9, 0xe, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0xf9be, 0x3c0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c0ef9be, 0x0, 0x0, 0x0}, v2_int64 = {0x3c0ef9be, 0x0}, uint128 = 0x3c0ef9be}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_double = {0x3f7fff2b, 0x0}, v16_int8 = {0x2b, 0xff, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xff2b, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7fff2b, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7fff2b, 0x0}, uint128 = 0x3f7fff2b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x389fb50f, 0x0, 0x0, 0x0}, v2_double = {0x389fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x38, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x389f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x389fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x389fb50f, 0x0}, uint128 = 0x389fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.008726535. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff70eaa1508` and is now `0x7ff70eaa150d`. The instruction is 5 bytes long (`e8 9d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 341, line 134: `mulss xmm0, [Away]`

*so far from the middle*

```text
(gdb) x/i $rip
=> 0x7ff70eaa150d <main.main_Next+75>:    mulss  xmm0,DWORD PTR [rip+0x119b6c]        # 0x7ff70ebbb081 <Away>
(gdb) x/4xb 0x7ff70ebbb081
0x7ff70ebbb081 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1515     <main.main_Next+83>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70ebbb081
0x7ff70ebbb081 <Away>:    0x00    0x00    0x5c    0xc3
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70ebbb081`. That is the place that we call `Away`. It calculates with the lowest float of each register: 0.008726535 × -220 = -1.919838. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff70eaa150d` and is now `0x7ff70eaa1515`. The instruction is 8 bytes long (`f3 0f 59 05 6c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb081` (`Away`): `00 00 5c c3`. The lowest byte stands first. Reading does not change them. As a float that is -220.

#### Step 21 of 341, line 135: `movss [Eye+4], xmm0`

*Y of the eye*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1515 <main.main_Next+83>:    movss  DWORD PTR [rip+0x324dd3],xmm0        # 0x7ff70edc62f0 <Eye+4>
(gdb) x/4xb 0x7ff70edc62f0
0x7ff70edc62f0 <Eye+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa151d     <main.main_Next+91>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) x/4xb 0x7ff70edc62f0
0x7ff70edc62f0 <Eye+4>:    0x3f    0xbd    0xf5    0xbf
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_double = {0xbff5bd3f, 0x0}, v16_int8 = {0x3f, 0xbd, 0xf5, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xbd3f, 0xbff5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbff5bd3f, 0x0, 0x0, 0x0}, v2_int64 = {0xbff5bd3f, 0x0}, uint128 = 0xbff5bd3f}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff70edc62f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is -1.919838.
- **Registers:**  `rip` was `0x7ff70eaa1515` and is now `0x7ff70eaa151d`. The instruction is 8 bytes long (`f3 0f 11 05 d3 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff70edc62f0` were `00 00 00 00` and are now `3f bd f5 bf`. The lowest byte stands first. As a float that is -1.919838.

#### Step 22 of 341, line 136: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff70eaa151d <main.main_Next+91>:    call   0x7ff70eaa4550 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1522     <main.main_Next+96>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032      * eflags 0x206              [ PF IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_double = {0x3f708fb6, 0x0}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x8fb6, 0x3f70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f708fb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f708fb6, 0x0}, uint128 = 0x3f708fb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_double = {0x3f44e6f4, 0x0}, v16_int8 = {0xf4, 0xe6, 0x44, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe6f4, 0x3f44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f44e6f4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f44e6f4, 0x0}, uint128 = 0x3f44e6f4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b439a21, 0x0, 0x0, 0x0}, v2_double = {0x3b439a21, 0x0}, v16_int8 = {0x21, 0x9a, 0x43, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x9a21, 0x3b43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b439a21, 0x0, 0x0, 0x0}, v2_int64 = {0x3b439a21, 0x0}, uint128 = 0x3b439a21}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1bb4, 0x0}, v16_int8 = {0xb4, 0x1b, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1bb4, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1bb4, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1bb4, 0x0}, uint128 = 0x3eaf1bb4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_double = {0x3eaf1d43, 0x0}, v16_int8 = {0x43, 0x1d, 0xaf, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1d43, 0x3eaf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d43, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaf1d43, 0x0}, uint128 = 0x3eaf1d43}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff70eaa151d` and is now `0x7ff70eaa1522`. The instruction is 5 bytes long (`e8 2e 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 341, line 137: `lea rcx, [Cube_Corners]`

*load the corners*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1522 <main.main_Next+96>:    lea    rcx,[rip+0x119adc]        # 0x7ff70ebbb005 <Cube_Corners>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1529     <main.main_Next+103>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
* rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x4045080          67391616               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff70ebbb005` goes into `rcx`. This is the address of `Cube_Corners`.
- **Registers:**  `rcx` was `0x4100` and is now `0x7ff70ebbb005`. `rip` was `0x7ff70eaa1522` and is now `0x7ff70eaa1529`. The instruction is 7 bytes long (`48 8d 0d dc 9a 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 341, line 138: `lea rdx, [Cube_Edges]`

*load the edges*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1529 <main.main_Next+103>:    lea    rdx,[rip+0x119b35]        # 0x7ff70ebbb065 <Cube_Edges>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffca0           6290592              * rip    0x7ff70eaa1530     <main.main_Next+110>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
* rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff70ebbb065` goes into `rdx`. This is the address of `Cube_Edges`.
- **Registers:**  `rdx` was `0x4045080` and is now `0x7ff70ebbb065`. `rip` was `0x7ff70eaa1529` and is now `0x7ff70eaa1530`. The instruction is 7 bytes long (`48 8d 15 35 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 341, line 139: `mov r8d, 12`

*load the number of edges*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1530 <main.main_Next+110>:    mov    r8d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xc                12                   * rip    0x7ff70eaa1536     <main.main_Next+116>
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
0x5ffe80:    0x0000000000000001    0x00007ff70eaa10c9
```

- **What:** It puts the number 12 (in hex `0xc`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x5ffca0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffca0` and is now `0xc`. `rip` was `0x7ff70eaa1530` and is now `0x7ff70eaa1536`. The instruction is 6 bytes long (`41 b8 0c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 341, line 140: `call Draw_Edges`

*draw them*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1536 <main.main_Next+116>:    call   0x7ff70eaa1450 <Draw_Edges.Draw_Edges_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1450     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff70eaa153b    0x00007ff70ee33490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff70ee33490    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff70eaa153b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Edges`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff70eaa1536` and is now `0x7ff70eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `3b 15 aa 0e f7 7f 00 00`. As a number that is `0x7ff70eaa153b`.

#### Step 27 of 341, line 78: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1450 <Draw_Edges.Draw_Edges_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1451     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff70ee33490
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff70ee33490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff70eaa1450` and is now `0x7ff70eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `90 34 e3 0e f7 7f 00 00`. As a number that is `0x7ff70ee33490`.

#### Step 28 of 341, line 79: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1451 <Draw_Edges.Draw_Edges_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1453     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff70ee33490
0x5ffe48:    0x00007ff70eaa153b    0x00007ff70ee33490
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff70eaa1451` and is now `0x7ff70eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 29 of 341, line 80: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1453 <Draw_Edges.Draw_Edges_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1455     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
0x5ffe50:    0x00007ff70ee33490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number 1019104 (in hex `0xf8ce0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff70eaa1453` and is now `0x7ff70eaa1455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `e0 8c 0f 00 00 00 00 00`. As a number that is 1019104 (in hex `0xf8ce0`).

#### Step 30 of 341, line 81: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1455 <Draw_Edges.Draw_Edges_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1459     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ee33490     140699083420816        r9  0x7ff70ee2b098     140699083387032      * eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff70eaa1455` and is now `0x7ff70eaa1459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 341, line 82: `mov rbx, rcx`

*keep the corners*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1459 <Draw_Edges.Draw_Edges_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa145c     <Draw_Edges.Draw_Ed…
* rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff70ebbb005`. Before, `rbx` held `0x7ff70ee33490`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff70ee33490` and is now `0x7ff70ebbb005`. `rip` was `0x7ff70eaa1459` and is now `0x7ff70eaa145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 341, line 83: `mov r12, rdx`

*keep the edges*

```text
(gdb) x/i $rip
=> 0x7ff70eaa145c <Draw_Edges.Draw_Edges_Push_Registers+12>:    mov    r12,rdx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa145f     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xf8ce0            1019104                es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It copies 8 bytes from `rdx` into `r12`. The number is `0x7ff70ebbb065`. Before, `r12` held `1`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff70ebbb065`. `rip` was `0x7ff70eaa145c` and is now `0x7ff70eaa145f`. The instruction is 3 bytes long (`49 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 341, line 84: `mov r13d, r8d`

*keep their number*

```text
(gdb) x/i $rip
=> 0x7ff70eaa145f <Draw_Edges.Draw_Edges_Push_Registers+15>:    mov    r13d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1462     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                   * r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It copies 4 bytes from `r8d` into `r13d`. The number is 12 (in hex `0xc`). Before, `r13d` held `0xf8ce0`. That old number is gone now. `r8d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0xf8ce0` and is now `0xc`. `rip` was `0x7ff70eaa145f` and is now `0x7ff70eaa1462`. The instruction is 3 bytes long (`45 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 341, line 86: `movzx eax, byte [r12]`

*load the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1462 <Draw_Edges.Draw_Edges_Next>:    movzx  eax,BYTE PTR [r12]
(gdb) x/1xb 0x7ff70ebbb065
0x7ff70ebbb065 <Cube_Edges>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1467     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x202              [ IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb065
0x7ff70ebbb065 <Cube_Edges>:    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb065`. That is the address: `0x7ff70ebbb065`. That is the place that we call `Cube_Edges`. It takes the small number `0` from the memory at `[r12]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff70eaa1462` and is now `0x7ff70eaa1467`. The instruction is 5 bytes long (`41 0f b6 04 24`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb065` (`Cube_Edges`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 35 of 341, line 87: `imul eax, eax, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1467 <Draw_Edges.Draw_Edges_Next+5>:    imul   eax,eax,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa146a     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032      * eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 0 × 12 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff70eaa1467` and is now `0x7ff70eaa146a`. The instruction is 3 bytes long (`6b c0 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 341, line 88: `movzx r10d, byte [r12+1]`

*load the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa146a <Draw_Edges.Draw_Edges_Next+8>:    movzx  r10d,BYTE PTR [r12+0x1]
(gdb) x/1xb 0x7ff70ebbb066
0x7ff70ebbb066 <Cube_Edges+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1470     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0x1                1                      cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
(gdb) x/1xb 0x7ff70ebbb066
0x7ff70ebbb066 <Cube_Edges+1>:    0x01
```

- **What:** First the processor works out the address. `r12` holds `0x7ff70ebbb065`. It calculates `r12+0x1` and gets `0x7ff70ebbb066`. That is the place that we call `Cube_Edges+1`. It takes the small number `1` from the memory at `[r12+1]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x7ff70eaa146a` and is now `0x7ff70eaa1470`. The instruction is 6 bytes long (`45 0f b6 54 24 01`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff70ebbb066` (`Cube_Edges+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 37 of 341, line 89: `imul r10d, r10d, 12`

*12 bytes for each corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1470 <Draw_Edges.Draw_Edges_Next+14>:    imul   r10d,r10d,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1474     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981      * r10 0xc                12                     cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** It multiplies with a sign: 1 × 12 = 12. The result goes into `r10d`.
- **Registers:**  `r10` was `0x1` and is now `0xc`. `rip` was `0x7ff70eaa1470` and is now `0x7ff70eaa1474`. The instruction is 4 bytes long (`45 6b d2 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 341, line 90: `lea rcx, [rbx+rax]`

*address of the first corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1474 <Draw_Edges.Draw_Edges_Next+18>:    lea    rcx,[rbx+rax*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa1478     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0xc                12                     cs     0x33               51
  rdx 0x7ff70ebbb065     140699080831077        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `rax` holds `0`. The result `0x7ff70ebbb005` goes into `rcx`. This is the address of `Cube_Corners`.
- **Registers:**  `rip` was `0x7ff70eaa1474` and is now `0x7ff70eaa1478`. The instruction is 4 bytes long (`48 8d 0c 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 341, line 91: `lea rdx, [rbx+r10]`

*address of the second corner*

```text
(gdb) x/i $rip
=> 0x7ff70eaa1478 <Draw_Edges.Draw_Edges_Next+22>:    lea    rdx,[rbx+r10*1]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xc                12                   * rip    0x7ff70eaa147c     <Draw_Edges.Draw_Ed…
  rbx 0x7ff70ebbb005     140699080830981        r9  0x7ff70ee2b098     140699083387032        eflags 0x206              [ PF IF ]
  rcx 0x7ff70ebbb005     140699080830981        r10 0xc                12                     cs     0x33               51
* rdx 0x7ff70ebbb011     140699080830993        r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff70ebbb065     140699080831077        ds     0x2b               43
  rdi 0x2d               45                     r13 0xc                12                     es     0x2b               43
  rbp 0x7ff70ee33498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0xf8870            1017968                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff70ee33490    0x00007ff70eaa45ad
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00000000000f8ce0    0x0000000000000001
0x5ffe40:    0x00007ff70ee33490    0x00007ff70eaa153b
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff70ebbb005` and `r10` holds 12 (in hex `0xc`). The result `0x7ff70ebbb011` goes into `rdx`. This is the address of `Cube_Corners+12`.
- **Registers:**  `rdx` was `0x7ff70ebbb065` and is now `0x7ff70ebbb011`. `rip` was `0x7ff70eaa1478` and is now `0x7ff70eaa147c`. The instruction is 4 bytes long (`4a 8d 14 13`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 39 of the 341 steps of `cube`.** You find all of them in the extra book [53-projection.pdf](../textbook/steps/53-projection.pdf).

The other steps follow in [Week 76a](../WEEK076/WEEK076a.md).

---

## More Programs

The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) shows the steps of the other programs of this chapter, too: `broken` (351), `fixed` (341), `floor` (760), `fly` (972).

[Back to Week 75](WEEK075.md)
