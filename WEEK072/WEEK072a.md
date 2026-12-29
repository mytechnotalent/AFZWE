# Week 72a: Every Line and Every Step in GDB

This is the second notebook of [Week 72](WEEK072.md), *Angles, Sine and Cosine: One Number for Every Direction*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `circle.asm`: the source code

```nasm
;
; FILE: circle.asm
;
; DESCRIPTION:
; Draws a circle out of 72 points.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_X:
  dd        320.0                                               ; middle of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
Radius:
  dd        150.0                                               ; pixels from the middle
Small_Step:
  dd        5.0                                                 ; degrees between two points

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Angle:
  resd      1                                                   ; angle of this point

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks around the middle, five degrees at a time.
;
; @details Cosine says how far across, sine how far up.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       dword [Angle], 0                                    ; begin in the east
  mov       r13d, 72                                            ; 72 points
.main_Point:
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  addss     xmm0, [Middle_X]                                    ; from the middle
  cvtss2si  ebx, xmm0                                           ; X as a whole number
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the point
  movss     xmm0, [Angle]                                       ; load the angle
  addss     xmm0, [Small_Step]                                  ; a little further
  movss     [Angle], xmm0                                       ; store it
  dec       r13d                                                ; one point less to do
  jnz       .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`     | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`       | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern Cosine`             | `Cosine` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`      | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Next_Picture`       | `Next_Picture` is not in this file. The linker finds it in another file. |
| 20       | `extern Open_Screen`        | `Open_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern Show_Picture`       | `Show_Picture` is not in this file. The linker finds it in another file. |
| 22       | `extern Sine`               | `Sine` is not in this file. The linker finds it in another file. |
| 24       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "Circle", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Middle_X:`                 | A name for the memory that follows. In the code, `Middle_X` is the address of its first byte, and `[Middle_X]` is what lies there. |
| 34       | `dd 320.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 35       | `Middle_Y:`                 | A name for the memory that follows. In the code, `Middle_Y` is the address of its first byte, and `[Middle_Y]` is what lies there. |
| 36       | `dd 200.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 37       | `Radius:`                   | A name for the memory that follows. In the code, `Radius` is the address of its first byte, and `[Radius]` is what lies there. |
| 38       | `dd 150.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 39       | `Small_Step:`               | A name for the memory that follows. In the code, `Small_Step` is the address of its first byte, and `[Small_Step]` is what lies there. |
| 40       | `dd 5.0`                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 46       | `section .bss`              | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 47       | `Angle:`                    | A name for the memory that follows. In the code, `Angle` is the address of its first byte, and `[Angle]` is what lies there. |
| 48       | `resd 1`                    | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 54       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 64       | `main:`                     | The function `main` begins here. What it does: Walks around the middle, five degrees at a time. |
| 65       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 66       | `push rbx`                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 67       | `push r12`                  | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `push r13`                  | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `sub rsp, 48`               | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 70       | `lea rcx, [Title]`          | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `call Open_Screen`          | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 72       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 73       | `call Next_Picture`         | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 74       | `test eax, eax`             | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 75       | `jz .main_Close`            | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 76       | `mov dword [Angle], 0`      | It copies the number 0 into the memory at the place that is called `Angle` (4 bytes). The old number there is gone. No flag changes. |
| 77       | `mov r13d, 72`              | It puts the number 72 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 78       | `.main_Point:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 79       | `movss xmm0, [Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 80       | `call Cosine`               | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 81       | `mulss xmm0, [Radius]`      | It multiplies `xmm0` by the number in memory at the place that is called `Radius`. These are floats. The result stays in `xmm0`. No flag changes. |
| 82       | `addss xmm0, [Middle_X]`    | It adds the number in memory at the place that is called `Middle_X` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 83       | `cvtss2si ebx, xmm0`        | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `ebx`. No flag changes. |
| 84       | `movss xmm0, [Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 85       | `call Sine`                 | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 86       | `mulss xmm0, [Radius]`      | It multiplies `xmm0` by the number in memory at the place that is called `Radius`. These are floats. The result stays in `xmm0`. No flag changes. |
| 87       | `movss xmm1, [Middle_Y]`    | It reads a float (4 bytes) from the memory at the place that is called `Middle_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 88       | `subss xmm1, xmm0`          | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 89       | `cvtss2si r12d, xmm1`       | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm1` and puts the result into `r12d`. No flag changes. |
| 90       | `mov ecx, ebx`              | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 91       | `mov edx, r12d`             | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov r8d, 4`                | It puts the number 4 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 93       | `mov r9d, 4`                | It puts the number 4 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 94       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 95       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 96       | `movss xmm0, [Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 97       | `addss xmm0, [Small_Step]`  | It adds the number in memory at the place that is called `Small_Step` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 98       | `movss [Angle], xmm0`       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Angle`. No flag changes. |
| 99       | `dec r13d`                  | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 100      | `jnz .main_Point`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 101      | `call Show_Picture`         | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 102      | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 103      | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 104      | `call Close_Screen`         | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 105      | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 106      | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 107      | `add rsp, 48`               | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 108      | `pop r13`                   | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop r12`                   | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `pop rbx`                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `circle` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK072
PS> ..\engine\build.ps1 circle
Built: circle.exe
PS> gdb -q .\circle.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7f7051450 in main ()
(gdb) x/i $rip
=> 0x7ff7f7051450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 72 circle
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 67, line 66: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f73e35d0     140702981699024        r8  0x67f7b0           6813616              * rip    0x7ff7f7051451     <main+1>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x679d88           6790536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x44cd1f6c7027     75647786184743         cs     0x33               51
  rdx 0x678c30           6786096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7f73e3490    0x00007ff7f70510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f7168140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7f73e3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7f7051450` and is now `0x7ff7f7051451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 3e f7 f7 7f 00 00`. As a number that is `0x7ff7f73e3490`.

#### Step 2 of 67, line 67: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f73e35d0     140702981699024        r8  0x67f7b0           6813616              * rip    0x7ff7f7051453     <main+3>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x679d88           6790536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x44cd1f6c7027     75647786184743         cs     0x33               51
  rdx 0x678c30           6786096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7f73e3490
0x5ffe88:    0x00007ff7f70510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7f7168140    0x00000000005ffedc
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7f7051451` and is now `0x7ff7f7051453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 67, line 68: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f73e35d0     140702981699024        r8  0x67f7b0           6813616              * rip    0x7ff7f7051455     <main+5>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x679d88           6790536                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x44cd1f6c7027     75647786184743         cs     0x33               51
  rdx 0x678c30           6786096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000678c30    0x0000000000000001
0x5ffe80:    0x00007ff7f73e3490    0x00007ff7f70510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f7168140
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 6786096 (in hex `0x678c30`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7f7051453` and is now `0x7ff7f7051455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `30 8c 67 00 00 00 00 00`. As a number that is 6786096 (in hex `0x678c30`).

#### Step 4 of 67, line 69: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051455 <main+5>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f73e35d0     140702981699024        r8  0x67f7b0           6813616              * rip    0x7ff7f7051459     <main+9>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x679d88           6790536              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x44cd1f6c7027     75647786184743         cs     0x33               51
  rdx 0x678c30           6786096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 48 = 6291008 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe40`. `rip` was `0x7ff7f7051455` and is now `0x7ff7f7051459`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 67, line 70: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7f7051459 <main+9>:    lea    rcx,[rip+0x119ba0]        # 0x7ff7f716b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7f73e35d0     140702981699024        r8  0x67f7b0           6813616              * rip    0x7ff7f7051460     <main+16>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x679d88           6790536                eflags 0x202              [ IF ]
* rcx 0x7ff7f716b000     140702979108864        r10 0x44cd1f6c7027     75647786184743         cs     0x33               51
  rdx 0x678c30           6786096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7f716b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7f716b000`. `rip` was `0x7ff7f7051459` and is now `0x7ff7f7051460`. The instruction is 7 bytes long (`48 8d 0d a0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 67, line 71: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7f7051460 <main+16>:    call   0x7ff7f70537c0 <Open_Screen>
(gdb) nexti
[New Thread 20956.0x4604]
[New Thread 20956.0x1afc]
[New Thread 20956.0x4304]
[New Thread 20956.0x17f0]
[Thread 20956.0x17f0 exited with code 0]
[New Thread 20956.0x2c58]
[New Thread 20956.0x60d0]
[New Thread 20956.0x994]
[New Thread 20956.0x59b0]
[Thread 20956.0x59b0 exited with code 0]
[Thread 20956.0x2c58 exited with code 1]
[New Thread 20956.0x2fd4]
[New Thread 20956.0x5f00]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7f7051465     <main.main_Next>
  rbx 0x7ff7f73e3490     140702981698704      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v8_half = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v4_float = {0x310035, 0x61002d, 0x67006e, 0x65006c}, v2_double = {0x61002d00310035, 0x65006c0067006e}, v16_int8 = {0x35, 0x0, 0x31, 0x0, 0x2d, 0x0, 0x61, 0x0, 0x6e, 0x0, 0x67, 0x0, 0x6c, 0x0, 0x65, 0x0}, v8_int16 = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v4_int32 = {0x310035, 0x61002d, 0x67006e, 0x65006c}, v2_int64 = {0x61002d00310035, 0x65006c0067006e}, uint128 = 0x65006c0067006e0061002d00310035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7f73e35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7f716b000` and is now `0x3c`. `rdx` was `0x678c30` and is now `0x71c18690`. `r8` was `0x67f7b0` and is now `0xe3830d20`. `r9` was `0x679d88` and is now `0xbeeb8da01859f727`. `r10` was `0x44cd1f6c7027` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7f7051460` and is now `0x7ff7f7051465`. The instruction is 5 bytes long (`e8 5b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 67, line 73: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7f7051465 <main.main_Next>:    call   0x7ff7f70537e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705146a     <main.main_Next+5>
  rbx 0x7ff7f73e3490     140702981698704      * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x3c` and is now `0x5ffdb0`. `rdx` was `0x71c18690` and is now `0x0`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x10000`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x246`. `rip` was `0x7ff7f7051465` and is now `0x7ff7f705146a`. The instruction is 5 bytes long (`e8 7b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 67, line 74: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7f705146a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705146c     <main.main_Next+7>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7f705146a` and is now `0x7ff7f705146c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 67, line 75: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7f705146c <main.main_Next+7>:    je     0x7ff7f7051512 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051472     <main.main_Next+13>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7f705146c` and is now `0x7ff7f7051472`. The instruction is 6 bytes long (`0f 84 a0 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 67, line 76: `mov dword [Angle], 0`

*begin in the east*

```text
(gdb) x/i $rip
=> 0x7ff7f7051472 <main.main_Next+13>:    mov    DWORD PTR [rip+0x16ebb4],0x0        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705147c     <main.main_Next+23>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It puts the number `0` into the memory at `[Angle]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff7f7051472` and is now `0x7ff7f705147c`. The instruction is 10 bytes long (`c7 05 b4 eb 16 00 00 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7f71c0030`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 67, line 77: `mov r13d, 72`

*72 points*

```text
(gdb) x/i $rip
=> 0x7ff7f705147c <main.main_Next+23>:    mov    r13d,0x48
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051482     <main.main_Point>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                   * r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number 72 (in hex `0x48`) into `r13d`. That fills 4 bytes. Before, `r13d` held `0x678c30`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x678c30` and is now `0x48`. `rip` was `0x7ff7f705147c` and is now `0x7ff7f7051482`. The instruction is 6 bytes long (`41 bd 48 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 67, line 79: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f7051482 <main.main_Point>:    movss  xmm0,DWORD PTR [rip+0x16eba6]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705148a     <main.main_Point+8>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f7051482` and is now `0x7ff7f705148a`. The instruction is 8 bytes long (`f3 0f 10 05 a6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 13 of 67, line 80: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff7f705148a <main.main_Point+8>:    call   0x7ff7f7051680 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705148f     <main.main_Point+13>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7f705148a` and is now `0x7ff7f705148f`. The instruction is 5 bytes long (`e8 f1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 67, line 81: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x7ff7f705148f <main.main_Point+13>:    mulss  xmm0,DWORD PTR [rip+0x119b78]        # 0x7ff7f716b00f <Radius>
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051497     <main.main_Point+21>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160023, 0x0, 0x0, 0x0}, v2_double = {0x43160023, 0x0}, v16_int8 = {0x23, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x23, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160023, 0x0, 0x0, 0x0}, v2_int64 = {0x43160023, 0x0}, uint128 = 0x43160023}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 1.000004 × 150 = 150.0005. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f705148f` and is now `0x7ff7f7051497`. The instruction is 8 bytes long (`f3 0f 59 05 78 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 15 of 67, line 82: `addss xmm0, [Middle_X]`

*from the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f7051497 <main.main_Point+21>:    addss  xmm0,DWORD PTR [rip+0x119b68]        # 0x7ff7f716b007 <Middle_X>
(gdb) x/4xb 0x7ff7f716b007
0x7ff7f716b007 <Middle_X>:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705149f     <main.main_Point+29>
  rbx 0x7ff7f73e3490     140702981698704        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b007
0x7ff7f716b007 <Middle_X>:    0x00    0x00    0xa0    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eb0012, 0x0, 0x0, 0x0}, v2_double = {0x43eb0012, 0x0}, v16_int8 = {0x12, 0x0, 0xeb, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eb0012, 0x0, 0x0, 0x0}, v2_int64 = {0x43eb0012, 0x0}, uint128 = 0x43eb0012}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b007`. That is the place that we call `Middle_X`. It calculates with the lowest float of each register: 150.0005 + 320 = 470.0005. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f7051497` and is now `0x7ff7f705149f`. The instruction is 8 bytes long (`f3 0f 58 05 68 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b007` (`Middle_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 16 of 67, line 83: `cvtss2si ebx, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7f705149f <main.main_Point+29>:    cvtss2si ebx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514a3     <main.main_Point+33>
* rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eb0012, 0x0, 0x0, 0x0}, v2_double = {0x43eb0012, 0x0}, v16_int8 = {0x12, 0x0, 0xeb, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x12, 0x43eb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eb0012, 0x0, 0x0, 0x0}, v2_int64 = {0x43eb0012, 0x0}, uint128 = 0x43eb0012}
```

- **What:** It makes a whole number from the float 470.0005. It rounds to the nearest whole number, and `ebx` becomes 470.
- **Registers:**  `rbx` was `0x7ff7f73e3490` and is now `0x1d6`. `rip` was `0x7ff7f705149f` and is now `0x7ff7f70514a3`. The instruction is 4 bytes long (`f3 0f 2d d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 67, line 84: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514a3 <main.main_Point+33>:    movss  xmm0,DWORD PTR [rip+0x16eb85]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514ab     <main.main_Point+41>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514a3` and is now `0x7ff7f70514ab`. The instruction is 8 bytes long (`f3 0f 10 05 85 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 18 of 67, line 85: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ab <main.main_Point+41>:    call   0x7ff7f705168a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514b0     <main.main_Point+46>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7f70514ab` and is now `0x7ff7f70514b0`. The instruction is 5 bytes long (`e8 da 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 67, line 86: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x7ff7f70514b0 <main.main_Point+46>:    mulss  xmm0,DWORD PTR [rip+0x119b57]        # 0x7ff7f716b00f <Radius>
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514b8     <main.main_Point+54>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0 × 150 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514b0` and is now `0x7ff7f70514b8`. The instruction is 8 bytes long (`f3 0f 59 05 57 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 20 of 67, line 87: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514b8 <main.main_Point+54>:    movss  xmm1,DWORD PTR [rip+0x119b4b]        # 0x7ff7f716b00b <Middle_Y>
(gdb) x/4xb 0x7ff7f716b00b
0x7ff7f716b00b <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514c0     <main.main_Point+62>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00b
0x7ff7f716b00b <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00b`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514b8` and is now `0x7ff7f70514c0`. The instruction is 8 bytes long (`f3 0f 10 0d 4b 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00b` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 21 of 67, line 88: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c0 <main.main_Point+62>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514c4     <main.main_Point+66>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It calculates with the lowest float of each register: 200 − 0 = 200. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514c0` and is now `0x7ff7f70514c4`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 67, line 89: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c4 <main.main_Point+66>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514c9     <main.main_Point+71>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It makes a whole number from the float 200. It rounds to the nearest whole number, and `r12d` becomes 200.
- **Registers:**  `r12` was `0x1` and is now `0xc8`. `rip` was `0x7ff7f70514c4` and is now `0x7ff7f70514c9`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 67, line 90: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c9 <main.main_Point+71>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514cb     <main.main_Point+73>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x1d6              470                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is 470 (in hex `0x1d6`). Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x1d6`. `rip` was `0x7ff7f70514c9` and is now `0x7ff7f70514cb`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 67, line 91: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7f70514cb <main.main_Point+73>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70514ce     <main.main_Point+76>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x1d6              470                    r10 0x0                0                      cs     0x33               51
* rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 200 (in hex `0xc8`). Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc8`. `rip` was `0x7ff7f70514cb` and is now `0x7ff7f70514ce`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 67, line 92: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ce <main.main_Point+76>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x4                4                    * rip    0x7ff7f70514d4     <main.main_Point+82>
  rbx 0x1d6              470                    r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x1d6              470                    r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff7f70514ce` and is now `0x7ff7f70514d4`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 67, line 93: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7f70514d4 <main.main_Point+82>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7f70514da     <main.main_Point+88>
  rbx 0x1d6              470                  * r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x1d6              470                    r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x4`. `rip` was `0x7ff7f70514d4` and is now `0x7ff7f70514da`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 67, line 94: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7f70514da <main.main_Point+88>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7f70514e2     <main.main_Point+96>
  rbx 0x1d6              470                    r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x1d6              470                    r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7f70514da` and is now `0x7ff7f70514e2`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 28 of 67, line 95: `call DrawRectangle`

*draw the point*

```text
(gdb) x/i $rip
=> 0x7ff7f70514e2 <main.main_Point+96>:    call   0x7ff7f71091d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9686750          157837136            * rip    0x7ff7f70514e7     <main.main_Point+10…
  rbx 0x1d6              470                  * r9  0x9686750          157837136              eflags 0x202              [ IF ]
* rcx 0x7ff7f73db048     140702981664840      * r10 0x970cfe0          158388192              cs     0x33               51
* rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4, 0x0, 0x0, 0x0}, v2_double = {0x4, 0x0}, v16_int8 = {0x4, 0x0 <repeats 15 times>}, v8_int16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4, 0x0, 0x0, 0x0}, v2_int64 = {0x4, 0x0}, uint128 = 0x4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1d6` and is now `0x7ff7f73db048`. `rdx` was `0xc8` and is now `0x9686750`. `r8` was `0x4` and is now `0x9686750`. `r9` was `0x4` and is now `0x9686750`. `r10` was `0x0` and is now `0x970cfe0`. `rip` was `0x7ff7f70514e2` and is now `0x7ff7f70514e7`. The instruction is 5 bytes long (`e8 e9 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 67, line 96: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514e7 <main.main_Point+101>:    movss  xmm0,DWORD PTR [rip+0x16eb41]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514ef     <main.main_Point+10…
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514e7` and is now `0x7ff7f70514ef`. The instruction is 8 bytes long (`f3 0f 10 05 41 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 30 of 67, line 97: `addss xmm0, [Small_Step]`

*a little further*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ef <main.main_Point+109>:    addss  xmm0,DWORD PTR [rip+0x119b1c]        # 0x7ff7f716b013 <Small_Step>
(gdb) x/4xb 0x7ff7f716b013
0x7ff7f716b013 <Small_Step>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514f7     <main.main_Point+11…
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b013
0x7ff7f716b013 <Small_Step>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b013`. That is the place that we call `Small_Step`. It calculates with the lowest float of each register: 0 + 5 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514ef` and is now `0x7ff7f70514f7`. The instruction is 8 bytes long (`f3 0f 58 05 1c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b013` (`Small_Step`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 31 of 67, line 98: `movss [Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff7f70514f7 <main.main_Point+117>:    movss  DWORD PTR [rip+0x16eb31],xmm0        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514ff     <main.main_Point+12…
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x48               72                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Angle]`. The number is 5.
- **Registers:**  `rip` was `0x7ff7f70514f7` and is now `0x7ff7f70514ff`. The instruction is 8 bytes long (`f3 0f 11 05 31 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7f71c0030` were `00 00 00 00` and are now `00 00 a0 40`. The lowest byte stands first. As a float that is 5.

#### Step 32 of 67, line 99: `dec r13d`

*one point less to do*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ff <main.main_Point+125>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f7051502     <main.main_Point+12…
  rbx 0x1d6              470                    r9  0x9686750          157837136            * eflags 0x206              [ PF IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                   * r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `r13d` held 72 (in hex `0x48`). `dec` subtracts 1, and now it holds 71 (in hex `0x47`).
- **Registers:**  `r13` was `0x48` and is now `0x47`. `rip` was `0x7ff7f70514ff` and is now `0x7ff7f7051502`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 67, line 100: `jnz .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7f7051502 <main.main_Point+128>:    jne    0x7ff7f7051482 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f7051482     <main.main_Point>
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x206              [ PF IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7f7051502` and is now `0x7ff7f7051482`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 67, line 79: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f7051482 <main.main_Point>:    movss  xmm0,DWORD PTR [rip+0x16eba6]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f705148a     <main.main_Point+8>
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x206              [ PF IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f7051482` and is now `0x7ff7f705148a`. The instruction is 8 bytes long (`f3 0f 10 05 a6 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 35 of 67, line 80: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff7f705148a <main.main_Point+8>:    call   0x7ff7f7051680 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f705148f     <main.main_Point+13>
  rbx 0x1d6              470                    r9  0x9686750          157837136            * eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f06bd, 0x0, 0x0, 0x0}, v2_double = {0x3f7f06bd, 0x0}, v16_int8 = {0xbd, 0x6, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6bd, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f06bd, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7f06bd, 0x0}, uint128 = 0x3f7f06bd}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2be7b4, 0x0, 0x0, 0x0}, v2_double = {0x3f2be7b4, 0x0}, v16_int8 = {0xb4, 0xe7, 0x2b, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe7b4, 0x3f2b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2be7b4, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2be7b4, 0x0}, uint128 = 0x3f2be7b4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x400cdae7, 0x0, 0x0, 0x0}, v2_double = {0x400cdae7, 0x0}, v16_int8 = {0xe7, 0xda, 0xc, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xdae7, 0x400c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x400cdae7, 0x0, 0x0, 0x0}, v2_int64 = {0x400cdae7, 0x0}, uint128 = 0x400cdae7}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.9961966. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7f705148a` and is now `0x7ff7f705148f`. The instruction is 5 bytes long (`e8 f1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 67, line 81: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x7ff7f705148f <main.main_Point+13>:    mulss  xmm0,DWORD PTR [rip+0x119b78]        # 0x7ff7f716b00f <Radius>
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f7051497     <main.main_Point+21>
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43156df3, 0x0, 0x0, 0x0}, v2_double = {0x43156df3, 0x0}, v16_int8 = {0xf3, 0x6d, 0x15, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6df3, 0x4315, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43156df3, 0x0, 0x0, 0x0}, v2_int64 = {0x43156df3, 0x0}, uint128 = 0x43156df3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0.9961966 × 150 = 149.4295. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f705148f` and is now `0x7ff7f7051497`. The instruction is 8 bytes long (`f3 0f 59 05 78 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 37 of 67, line 82: `addss xmm0, [Middle_X]`

*from the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f7051497 <main.main_Point+21>:    addss  xmm0,DWORD PTR [rip+0x119b68]        # 0x7ff7f716b007 <Middle_X>
(gdb) x/4xb 0x7ff7f716b007
0x7ff7f716b007 <Middle_X>:    0x00    0x00    0xa0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f705149f     <main.main_Point+29>
  rbx 0x1d6              470                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b007
0x7ff7f716b007 <Middle_X>:    0x00    0x00    0xa0    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_double = {0x43eab6fa, 0x0}, v16_int8 = {0xfa, 0xb6, 0xea, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_int64 = {0x43eab6fa, 0x0}, uint128 = 0x43eab6fa}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b007`. That is the place that we call `Middle_X`. It calculates with the lowest float of each register: 149.4295 + 320 = 469.4295. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f7051497` and is now `0x7ff7f705149f`. The instruction is 8 bytes long (`f3 0f 58 05 68 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b007` (`Middle_X`): `00 00 a0 43`. The lowest byte stands first. Reading does not change them. As a float that is 320.

#### Step 38 of 67, line 83: `cvtss2si ebx, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7f705149f <main.main_Point+29>:    cvtss2si ebx,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514a3     <main.main_Point+33>
* rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_double = {0x43eab6fa, 0x0}, v16_int8 = {0xfa, 0xb6, 0xea, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xb6fa, 0x43ea, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43eab6fa, 0x0, 0x0, 0x0}, v2_int64 = {0x43eab6fa, 0x0}, uint128 = 0x43eab6fa}
```

- **What:** It makes a whole number from the float 469.4295. It rounds to the nearest whole number, and `ebx` becomes 469.
- **Registers:**  `rbx` was `0x1d6` and is now `0x1d5`. `rip` was `0x7ff7f705149f` and is now `0x7ff7f70514a3`. The instruction is 4 bytes long (`f3 0f 2d d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 67, line 84: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514a3 <main.main_Point+33>:    movss  xmm0,DWORD PTR [rip+0x16eb85]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514ab     <main.main_Point+41>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514a3` and is now `0x7ff7f70514ab`. The instruction is 8 bytes long (`f3 0f 10 05 85 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 40 of 67, line 85: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ab <main.main_Point+41>:    call   0x7ff7f705168a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514b0     <main.main_Point+46>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db27eb6, 0x0, 0x0, 0x0}, v2_double = {0x3db27eb6, 0x0}, v16_int8 = {0xb6, 0x7e, 0xb2, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x7eb6, 0x3db2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db27eb6, 0x0, 0x0, 0x0}, v2_int64 = {0x3db27eb6, 0x0}, uint128 = 0x3db27eb6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7facda, 0x0, 0x0, 0x0}, v2_double = {0x3f7facda, 0x0}, v16_int8 = {0xda, 0xac, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xacda, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7facda, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7facda, 0x0}, uint128 = 0x3f7facda}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3bf98ae6, 0x0, 0x0, 0x0}, v2_double = {0x3bf98ae6, 0x0}, v16_int8 = {0xe6, 0x8a, 0xf9, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0x8ae6, 0x3bf9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3bf98ae6, 0x0, 0x0, 0x0}, v2_int64 = {0x3bf98ae6, 0x0}, uint128 = 0x3bf98ae6}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.08715574. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7f70514ab` and is now `0x7ff7f70514b0`. The instruction is 5 bytes long (`e8 da 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 67, line 86: `mulss xmm0, [Radius]`

*as far as the radius*

```text
(gdb) x/i $rip
=> 0x7ff7f70514b0 <main.main_Point+46>:    mulss  xmm0,DWORD PTR [rip+0x119b57]        # 0x7ff7f716b00f <Radius>
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514b8     <main.main_Point+54>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00f
0x7ff7f716b00f <Radius>:    0x00    0x00    0x16    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41512c7d, 0x0, 0x0, 0x0}, v2_double = {0x41512c7d, 0x0}, v16_int8 = {0x7d, 0x2c, 0x51, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41512c7d, 0x0, 0x0, 0x0}, v2_int64 = {0x41512c7d, 0x0}, uint128 = 0x41512c7d}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00f`. That is the place that we call `Radius`. It calculates with the lowest float of each register: 0.08715574 × 150 = 13.07336. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514b0` and is now `0x7ff7f70514b8`. The instruction is 8 bytes long (`f3 0f 59 05 57 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00f` (`Radius`): `00 00 16 43`. The lowest byte stands first. Reading does not change them. As a float that is 150.

#### Step 42 of 67, line 87: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514b8 <main.main_Point+54>:    movss  xmm1,DWORD PTR [rip+0x119b4b]        # 0x7ff7f716b00b <Middle_Y>
(gdb) x/4xb 0x7ff7f716b00b
0x7ff7f716b00b <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514c0     <main.main_Point+62>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b00b
0x7ff7f716b00b <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b00b`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514b8` and is now `0x7ff7f70514c0`. The instruction is 8 bytes long (`f3 0f 10 0d 4b 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b00b` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 43 of 67, line 88: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c0 <main.main_Point+62>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514c4     <main.main_Point+66>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41512c7d, 0x0, 0x0, 0x0}, v2_double = {0x41512c7d, 0x0}, v16_int8 = {0x7d, 0x2c, 0x51, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x2c7d, 0x4151, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41512c7d, 0x0, 0x0, 0x0}, v2_int64 = {0x41512c7d, 0x0}, uint128 = 0x41512c7d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433aed38, 0x0, 0x0, 0x0}, v2_double = {0x433aed38, 0x0}, v16_int8 = {0x38, 0xed, 0x3a, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433aed38, 0x0, 0x0, 0x0}, v2_int64 = {0x433aed38, 0x0}, uint128 = 0x433aed38}
```

- **What:** It calculates with the lowest float of each register: 200 − 13.07336 = 186.9266. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514c0` and is now `0x7ff7f70514c4`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 67, line 89: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c4 <main.main_Point+66>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514c9     <main.main_Point+71>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433aed38, 0x0, 0x0, 0x0}, v2_double = {0x433aed38, 0x0}, v16_int8 = {0x38, 0xed, 0x3a, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xed38, 0x433a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433aed38, 0x0, 0x0, 0x0}, v2_int64 = {0x433aed38, 0x0}, uint128 = 0x433aed38}
```

- **What:** It makes a whole number from the float 186.9266. It rounds to the nearest whole number, and `r12d` becomes 187.
- **Registers:**  `r12` was `0xc8` and is now `0xbb`. `rip` was `0x7ff7f70514c4` and is now `0x7ff7f70514c9`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 67, line 90: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7f70514c9 <main.main_Point+71>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514cb     <main.main_Point+73>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
* rcx 0x1d5              469                    r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is 469 (in hex `0x1d5`). Before, `ecx` held `0xf73db048`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7f73db048` and is now `0x1d5`. `rip` was `0x7ff7f70514c9` and is now `0x7ff7f70514cb`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 67, line 91: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7f70514cb <main.main_Point+73>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9686750          157837136            * rip    0x7ff7f70514ce     <main.main_Point+76>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x1d5              469                    r10 0x970cfe0          158388192              cs     0x33               51
* rdx 0xbb               187                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 187 (in hex `0xbb`). Before, `edx` held `0x9686750`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x9686750` and is now `0xbb`. `rip` was `0x7ff7f70514cb` and is now `0x7ff7f70514ce`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 67, line 92: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ce <main.main_Point+76>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x4                4                    * rip    0x7ff7f70514d4     <main.main_Point+82>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x1d5              469                    r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0xbb               187                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9686750`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9686750` and is now `0x4`. `rip` was `0x7ff7f70514ce` and is now `0x7ff7f70514d4`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 67, line 93: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7f70514d4 <main.main_Point+82>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7f70514da     <main.main_Point+88>
  rbx 0x1d5              469                  * r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x1d5              469                    r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0xbb               187                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9686750`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9686750` and is now `0x4`. `rip` was `0x7ff7f70514d4` and is now `0x7ff7f70514da`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 67, line 94: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7f70514da <main.main_Point+88>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7f70514e2     <main.main_Point+96>
  rbx 0x1d5              469                    r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x1d5              469                    r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0xbb               187                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff7f70514da` and is now `0x7ff7f70514e2`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe60`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 50 of 67, line 95: `call DrawRectangle`

*draw the point*

```text
(gdb) x/i $rip
=> 0x7ff7f70514e2 <main.main_Point+96>:    call   0x7ff7f71091d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9686750          157837136            * rip    0x7ff7f70514e7     <main.main_Point+10…
  rbx 0x1d5              469                  * r9  0x9686750          157837136              eflags 0x202              [ IF ]
* rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
* rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x433b0000, 0x0, 0x0, 0x0}, v2_double = {0x433b0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3b, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x433b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x433b0000, 0x0, 0x0, 0x0}, v2_int64 = {0x433b0000, 0x0}, uint128 = 0x433b0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4, 0x0, 0x0, 0x0}, v2_double = {0x4, 0x0}, v16_int8 = {0x4, 0x0 <repeats 15 times>}, v8_int16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4, 0x0, 0x0, 0x0}, v2_int64 = {0x4, 0x0}, uint128 = 0x4}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1d5` and is now `0x7ff7f73db048`. `rdx` was `0xbb` and is now `0x9686750`. `r8` was `0x4` and is now `0x9686750`. `r9` was `0x4` and is now `0x9686750`. `rip` was `0x7ff7f70514e2` and is now `0x7ff7f70514e7`. The instruction is 5 bytes long (`e8 e9 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 67, line 96: `movss xmm0, [Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7f70514e7 <main.main_Point+101>:    movss  xmm0,DWORD PTR [rip+0x16eb41]        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514ef     <main.main_Point+10…
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00000, 0x0, 0x0, 0x0}, v2_double = {0x40a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00000, 0x0}, uint128 = 0x40a00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from the memory at `[Angle]` into `xmm0`. The number is 5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7f70514e7` and is now `0x7ff7f70514ef`. The instruction is 8 bytes long (`f3 0f 10 05 41 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f71c0030`: `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 52 of 67, line 97: `addss xmm0, [Small_Step]`

*a little further*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ef <main.main_Point+109>:    addss  xmm0,DWORD PTR [rip+0x119b1c]        # 0x7ff7f716b013 <Small_Step>
(gdb) x/4xb 0x7ff7f716b013
0x7ff7f716b013 <Small_Step>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514f7     <main.main_Point+11…
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f716b013
0x7ff7f716b013 <Small_Step>:    0x00    0x00    0xa0    0x40
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f716b013`. That is the place that we call `Small_Step`. It calculates with the lowest float of each register: 5 + 5 = 10. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7f70514ef` and is now `0x7ff7f70514f7`. The instruction is 8 bytes long (`f3 0f 58 05 1c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7f716b013` (`Small_Step`): `00 00 a0 40`. The lowest byte stands first. Reading does not change them. As a float that is 5.

#### Step 53 of 67, line 98: `movss [Angle], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff7f70514f7 <main.main_Point+117>:    movss  DWORD PTR [rip+0x16eb31],xmm0        # 0x7ff7f71c0030 <Angle>
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0xa0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f70514ff     <main.main_Point+12…
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x47               71                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/4xb 0x7ff7f71c0030
0x7ff7f71c0030 <Angle>:    0x00    0x00    0x20    0x41
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7f71c0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Angle]`. The number is 10.
- **Registers:**  `rip` was `0x7ff7f70514f7` and is now `0x7ff7f70514ff`. The instruction is 8 bytes long (`f3 0f 11 05 31 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7f71c0030` were `00 00 a0 40` and are now `00 00 20 41`. The lowest byte stands first. As a float that is 10.

#### Step 54 of 67, line 99: `dec r13d`

*one point less to do*

```text
(gdb) x/i $rip
=> 0x7ff7f70514ff <main.main_Point+125>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f7051502     <main.main_Point+12…
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                   * r13 0x46               70                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `r13d` held 71 (in hex `0x47`). `dec` subtracts 1, and now it holds 70 (in hex `0x46`).
- **Registers:**  `r13` was `0x47` and is now `0x46`. `rip` was `0x7ff7f70514ff` and is now `0x7ff7f7051502`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 67, line 100: `jnz .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7f7051502 <main.main_Point+128>:    jne    0x7ff7f7051482 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9686750          157837136            * rip    0x7ff7f7051482     <main.main_Point>
  rbx 0x1d5              469                    r9  0x9686750          157837136              eflags 0x202              [ IF ]
  rcx 0x7ff7f73db048     140702981664840        r10 0x970cfe0          158388192              cs     0x33               51
  rdx 0x9686750          157837136              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xbb               187                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7f7051502` and is now `0x7ff7f7051482`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+184
(gdb) continue
```

#### Step 56 of 67, line 101: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7f7051508 <main.main_Point+134>:    call   0x7ff7f7053824 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7f705150d     <main.main_Point+13…
  rbx 0x1d5              469                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x6abcf0           6995184              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x24a800           2402304                ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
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

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7f73db048` and is now `0x6abcf0`. `rdx` was `0x9686750` and is now `0x0`. `r8` was `0x9686750` and is now `0x0`. `r9` was `0x9686750` and is now `0x0`. `r10` was `0x970cfe0` and is now `0xc1f0`. `r11` was `0x246` and is now `0x24a800`. `rip` was `0x7ff7f7051508` and is now `0x7ff7f705150d`. The instruction is 5 bytes long (`e8 17 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 67, line 102: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7f705150d <main.main_Point+139>:    jmp    0x7ff7f7051465 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7f7051465     <main.main_Next>
  rbx 0x1d5              469                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6abcf0           6995184                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x24a800           2402304                ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7f705150d` and is now `0x7ff7f7051465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 67, line 73: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff7f7051465 <main.main_Next>:    call   0x7ff7f70537e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7f705146a     <main.main_Next+5>
  rbx 0x1d5              469                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6abcf0           6995184              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x24a800           2402304                ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff7f7051465` and is now `0x7ff7f705146a`. The instruction is 5 bytes long (`e8 7b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 67, line 74: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7f705146a <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7f705146c     <main.main_Next+7>
  rbx 0x1d5              469                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x6abcf0           6995184                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x24a800           2402304                ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7f705146a` and is now `0x7ff7f705146c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 67, line 75: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7f705146c <main.main_Next+7>:    je     0x7ff7f7051512 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7f7051512     <main.main_Close>
  rbx 0x1d5              469                    r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x6abcf0           6995184                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x24a800           2402304                ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7f705146c` and is now `0x7ff7f7051512`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 67, line 104: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7f7051512 <main.main_Close>:    call   0x7ff7f7053832 <Close_Screen>
(gdb) nexti
[Thread 20956.0x5f00 exited with code 0]
[Thread 20956.0x2fd4 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051517     <main.main_Pop_Regi…
  rbx 0x1d5              469                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
* rdx 0x7ff7f7184aa3     140702979213987      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6abcf0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff7f7184aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff7f7184aa3`. `r11` was `0x24a800` and is now `0x246`. `rip` was `0x7ff7f7051512` and is now `0x7ff7f7051517`. The instruction is 5 bytes long (`e8 1b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 67, line 106: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7f7051517 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051519     <main.main_Pop_Regi…
  rbx 0x1d5              469                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff7f73e3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x0000000000678c30    0x0000000000000001
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7f7051517` and is now `0x7ff7f7051519`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 67, line 107: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051519 <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705151d     <main.main_Pop_Regi…
  rbx 0x1d5              469                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000678c30    0x0000000000000001
0x5ffe80:    0x00007ff7f73e3490    0x00007ff7f70510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f7168140
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 48 = 6291056 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe70`. `rip` was `0x7ff7f7051519` and is now `0x7ff7f705151d`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 67, line 108: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f705151d <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f705151f     <main.main_Pop_Regi…
  rbx 0x1d5              469                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xd5               213                    ds     0x2b               43
  rdi 0x2f               47                   * r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7f73e3490
0x5ffe88:    0x00007ff7f70510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7f7168140    0x00000000005ffedc
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6786096 (in hex `0x678c30`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x0` and is now `0x678c30`. `rip` was `0x7ff7f705151d` and is now `0x7ff7f705151f`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `30 8c 67 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 67, line 109: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f705151f <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051521     <main.main_Pop_Regi…
  rbx 0x1d5              469                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7f73e3490    0x00007ff7f70510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f7168140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xd5` and is now `0x1`. `rip` was `0x7ff7f705151f` and is now `0x7ff7f7051521`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 67, line 110: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7f7051521 <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f7051522     <main.main_Pop_Regi…
* rbx 0x7ff7f73e3490     140702981698704        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7f70510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7f7168140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7f73e3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1d5` and is now `0x7ff7f73e3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7f7051521` and is now `0x7ff7f7051522`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 3e f7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 67 of 67, line 111: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7f7051522 <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7f70510c9     <__tmainCRTStartup+…
  rbx 0x7ff7f73e3490     140702981698704        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7f7184aa3     140702979213987        cs     0x33               51
  rdx 0x7ff7f7184aa3     140702979213987        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x678c30           6786096                es     0x2b               43
  rbp 0x7ff7f73e3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6787c0           6784960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7f7168140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/23xb 0x7ff7f716b000
0x7ff7f716b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7f716b008 <Middle_X+1>:    0x00    0xa0    0x43    0x00    0x00    0x48    0x43    0x00
0x7ff7f716b010 <Radius+1>:    0x00    0x16    0x43    0x00    0x00    0xa0    0x40
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7f70510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7f7051522` and is now `0x7ff7f70510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 05 f7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `wave.asm`: the source code

```nasm
;
; FILE: wave.asm
;
; DESCRIPTION:
; Solution: draws the sine as a line.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
High:
  dd        120.0                                               ; pixels from the middle to the top

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the sine of all numbers from 0 to 639.
;
; @details One pixel is one degree.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin at the left edge
.main_Point:
  cvtsi2ss  xmm0, ebx                                           ; load X as a float
  call      Sine                                                ; its sine
  mulss     xmm0, [High]                                        ; as a number of pixels
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the point
  add       ebx, 2                                              ; two pixels to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`     | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`       | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern DrawRectangle`      | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern Next_Picture`       | `Next_Picture` is not in this file. The linker finds it in another file. |
| 19       | `extern Open_Screen`        | `Open_Screen` is not in this file. The linker finds it in another file. |
| 20       | `extern Show_Picture`       | `Show_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Sine`               | `Sine` is not in this file. The linker finds it in another file. |
| 23       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 29       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 31       | `db "Circle", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Middle_Y:`                 | A name for the memory that follows. In the code, `Middle_Y` is the address of its first byte, and `[Middle_Y]` is what lies there. |
| 33       | `dd 200.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 34       | `High:`                     | A name for the memory that follows. In the code, `High` is the address of its first byte, and `[High]` is what lies there. |
| 35       | `dd 120.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `main:`                     | The function `main` begins here. What it does: Draws the sine of all numbers from 0 to 639. |
| 52       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 53       | `push rbx`                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `push r12`                  | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `lea rcx, [Title]`          | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `call Open_Screen`          | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 58       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 59       | `call Next_Picture`         | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 60       | `test eax, eax`             | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 61       | `jz .main_Close`            | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 62       | `xor ebx, ebx`              | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 63       | `.main_Point:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 64       | `cvtsi2ss xmm0, ebx`        | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm0`. No flag changes. |
| 65       | `call Sine`                 | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 66       | `mulss xmm0, [High]`        | It multiplies `xmm0` by the number in memory at the place that is called `High`. These are floats. The result stays in `xmm0`. No flag changes. |
| 67       | `movss xmm1, [Middle_Y]`    | It reads a float (4 bytes) from the memory at the place that is called `Middle_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 68       | `subss xmm1, xmm0`          | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 69       | `cvtss2si r12d, xmm1`       | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm1` and puts the result into `r12d`. No flag changes. |
| 70       | `mov ecx, ebx`              | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 71       | `mov edx, r12d`             | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `mov r8d, 4`                | It puts the number 4 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `mov r9d, 4`                | It puts the number 4 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 74       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 75       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 76       | `add ebx, 2`                | It adds the number 2 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 77       | `cmp ebx, WIDTH`            | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `jb .main_Point`            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 79       | `call Show_Picture`         | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 80       | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 81       | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 82       | `call Close_Screen`         | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 83       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 84       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 86       | `pop r12`                   | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 87       | `pop rbx`                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 88       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `wave` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK072
PS> ..\engine\build.ps1 wave
Built: wave.exe
PS> gdb -q .\wave.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7c4a01450 in main ()
(gdb) x/i $rip
=> 0x7ff7c4a01450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 72 wave
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 50, line 53: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c4d935d0     140702136219088        r8  0x75e940           7727424              * rip    0x7ff7c4a01451     <main+1>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x759ce8           7707880                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf4646c891e78     268712154832504        cs     0x33               51
  rdx 0x758b90           7703440                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c4d93490    0x00007ff7c4a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c4b18100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7c4d93490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7c4a01450` and is now `0x7ff7c4a01451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 d9 c4 f7 7f 00 00`. As a number that is `0x7ff7c4d93490`.

#### Step 2 of 50, line 54: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c4d935d0     140702136219088        r8  0x75e940           7727424              * rip    0x7ff7c4a01453     <main+3>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x759ce8           7707880                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf4646c891e78     268712154832504        cs     0x33               51
  rdx 0x758b90           7703440                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c4d93490
0x5ffe88:    0x00007ff7c4a010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c4b18100    0x00000000005ffedc
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7c4a01451` and is now `0x7ff7c4a01453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 50, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c4d935d0     140702136219088        r8  0x75e940           7727424              * rip    0x7ff7c4a01457     <main+7>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x759ce8           7707880              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf4646c891e78     268712154832504        cs     0x33               51
  rdx 0x758b90           7703440                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff7c4a01453` and is now `0x7ff7c4a01457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 50, line 56: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff7c4b1b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c4d935d0     140702136219088        r8  0x75e940           7727424              * rip    0x7ff7c4a0145e     <main+14>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x759ce8           7707880                eflags 0x202              [ IF ]
* rcx 0x7ff7c4b1b000     140702133628928        r10 0xf4646c891e78     268712154832504        cs     0x33               51
  rdx 0x758b90           7703440                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c4b1b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7c4b1b000`. `rip` was `0x7ff7c4a01457` and is now `0x7ff7c4a0145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 50, line 57: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0145e <main+14>:    call   0x7ff7c4a03760 <Open_Screen>
(gdb) nexti
[New Thread 22644.0x2c60]
[New Thread 22644.0x4eb4]
[New Thread 22644.0xb70]
[New Thread 22644.0x592c]
[Thread 22644.0x592c exited with code 0]
[New Thread 22644.0x44cc]
[New Thread 22644.0x3718]
[New Thread 22644.0x357c]
[New Thread 22644.0x4838]
[Thread 22644.0x4838 exited with code 0]
[Thread 22644.0x44cc exited with code 1]
[New Thread 22644.0x3b2c]
[New Thread 22644.0xfe0]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7c4a01463     <main.main_Next>
  rbx 0x7ff7c4d93490     140702136218768      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v8_half = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v4_float = {0x310035, 0x61002d, 0x67006e, 0x65006c}, v2_double = {0x61002d00310035, 0x65006c0067006e}, v16_int8 = {0x35, 0x0, 0x31, 0x0, 0x2d, 0x0, 0x61, 0x0, 0x6e, 0x0, 0x67, 0x0, 0x6c, 0x0, 0x65, 0x0}, v8_int16 = {0x35, 0x31, 0x2d, 0x61, 0x6e, 0x67, 0x6c, 0x65}, v4_int32 = {0x310035, 0x61002d, 0x67006e, 0x65006c}, v2_int64 = {0x61002d00310035, 0x65006c0067006e}, uint128 = 0x65006c0067006e0061002d00310035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7c4d935d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7c4b1b000` and is now `0x3c`. `rdx` was `0x758b90` and is now `0x71c18690`. `r8` was `0x75e940` and is now `0xe3830d20`. `r9` was `0x759ce8` and is now `0xbeeb8da01859f727`. `r10` was `0xf4646c891e78` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7c4a0145e` and is now `0x7ff7c4a01463`. The instruction is 5 bytes long (`e8 fd 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 50, line 59: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01463 <main.main_Next>:    call   0x7ff7c4a03785 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01468     <main.main_Next+5>
  rbx 0x7ff7c4d93490     140702136218768      * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x3c` and is now `0x5ffdb0`. `rdx` was `0x71c18690` and is now `0x0`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x10000`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x246`. `rip` was `0x7ff7c4a01463` and is now `0x7ff7c4a01468`. The instruction is 5 bytes long (`e8 1d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 50, line 60: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01468 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a0146a     <main.main_Next+7>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7c4a01468` and is now `0x7ff7c4a0146a`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 50, line 61: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0146a <main.main_Next+7>:    je     0x7ff7c4a014c0 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a0146c     <main.main_Next+9>
  rbx 0x7ff7c4d93490     140702136218768        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c4a0146a` and is now `0x7ff7c4a0146c`. The instruction is 2 bytes long (`74 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 50, line 62: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0146c <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a0146e     <main.main_Point>
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xc4d93490` (with a sign that is -992398192).
- **Registers:**  `rbx` was `0x7ff7c4d93490` and is now `0x0`. `rip` was `0x7ff7c4a0146c` and is now `0x7ff7c4a0146e`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 50, line 64: `cvtsi2ss xmm0, ebx`

*load X as a float*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0146e <main.main_Point>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01472     <main.main_Point+4>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff7c4a0146e` and is now `0x7ff7c4a01472`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 50, line 65: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01472 <main.main_Point+4>:    call   0x7ff7c4a0162a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01477     <main.main_Point+9>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7c4a01472` and is now `0x7ff7c4a01477`. The instruction is 5 bytes long (`e8 b3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 50, line 66: `mulss xmm0, [High]`

*as a number of pixels*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01477 <main.main_Point+9>:    mulss  xmm0,DWORD PTR [rip+0x119b8c]        # 0x7ff7c4b1b00b <High>
(gdb) x/4xb 0x7ff7c4b1b00b
0x7ff7c4b1b00b <High>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a0147f     <main.main_Point+17>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7c4b1b00b
0x7ff7c4b1b00b <High>:    0x00    0x00    0xf0    0x42
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7c4b1b00b`. That is the place that we call `High`. It calculates with the lowest float of each register: 0 × 120 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7c4a01477` and is now `0x7ff7c4a0147f`. The instruction is 8 bytes long (`f3 0f 59 05 8c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c4b1b00b` (`High`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 13 of 50, line 67: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0147f <main.main_Point+17>:    movss  xmm1,DWORD PTR [rip+0x119b80]        # 0x7ff7c4b1b007 <Middle_Y>
(gdb) x/4xb 0x7ff7c4b1b007
0x7ff7c4b1b007 <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01487     <main.main_Point+25>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7c4b1b007
0x7ff7c4b1b007 <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7c4b1b007`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7c4a0147f` and is now `0x7ff7c4a01487`. The instruction is 8 bytes long (`f3 0f 10 0d 80 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c4b1b007` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 14 of 50, line 68: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01487 <main.main_Point+25>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a0148b     <main.main_Point+29>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It calculates with the lowest float of each register: 200 − 0 = 200. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7c4a01487` and is now `0x7ff7c4a0148b`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 50, line 69: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0148b <main.main_Point+29>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01490     <main.main_Point+34>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** It makes a whole number from the float 200. It rounds to the nearest whole number, and `r12d` becomes 200.
- **Registers:**  `r12` was `0x1` and is now `0xc8`. `rip` was `0x7ff7c4a0148b` and is now `0x7ff7c4a01490`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 50, line 70: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01490 <main.main_Point+34>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01492     <main.main_Point+36>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x0`. `rip` was `0x7ff7c4a01490` and is now `0x7ff7c4a01492`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 50, line 71: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01492 <main.main_Point+36>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a01495     <main.main_Point+39>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 200 (in hex `0xc8`). Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc8`. `rip` was `0x7ff7c4a01492` and is now `0x7ff7c4a01495`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 50, line 72: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01495 <main.main_Point+39>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x4                4                    * rip    0x7ff7c4a0149b     <main.main_Point+45>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff7c4a01495` and is now `0x7ff7c4a0149b`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 50, line 73: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0149b <main.main_Point+45>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7c4a014a1     <main.main_Point+51>
  rbx 0x0                0                    * r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x4`. `rip` was `0x7ff7c4a0149b` and is now `0x7ff7c4a014a1`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 50, line 74: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014a1 <main.main_Point+51>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7c4a014a9     <main.main_Point+59>
  rbx 0x0                0                      r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0xc8               200                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7c4a014a1` and is now `0x7ff7c4a014a9`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 21 of 50, line 75: `call DrawRectangle`

*draw the point*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014a9 <main.main_Point+59>:    call   0x7ff7c4ab9190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x966b850          157726800            * rip    0x7ff7c4a014ae     <main.main_Point+64>
  rbx 0x0                0                    * r9  0x966b850          157726800              eflags 0x202              [ IF ]
* rcx 0x7ff7c4d8b048     140702136184904      * r10 0x971cfd0          158453712              cs     0x33               51
* rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4, 0x0, 0x0, 0x0}, v2_double = {0x4, 0x0}, v16_int8 = {0x4, 0x0 <repeats 15 times>}, v8_int16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4, 0x0, 0x0, 0x0}, v2_int64 = {0x4, 0x0}, uint128 = 0x4}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x0` and is now `0x7ff7c4d8b048`. `rdx` was `0xc8` and is now `0x966b850`. `r8` was `0x4` and is now `0x966b850`. `r9` was `0x4` and is now `0x966b850`. `r10` was `0x0` and is now `0x971cfd0`. `rip` was `0x7ff7c4a014a9` and is now `0x7ff7c4a014ae`. The instruction is 5 bytes long (`e8 e2 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 50, line 76: `add ebx, 2`

*two pixels to the right*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014ae <main.main_Point+64>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a014b1     <main.main_Point+67>
* rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `ebx` held `0`. The processor calculates 0 + 2 = 2 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x2`. `rip` was `0x7ff7c4a014ae` and is now `0x7ff7c4a014b1`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 50, line 77: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014b1 <main.main_Point+67>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a014b7     <main.main_Point+73>
  rbx 0x2                2                      r9  0x966b850          157726800            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 640 (in hex `0x280`). Secretly it subtracts: 2 − 640 = -638. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c4a014b1` and is now `0x7ff7c4a014b7`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 50, line 78: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014b7 <main.main_Point+73>:    jb     0x7ff7c4a0146e <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a0146e     <main.main_Point>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c4a014b7` and is now `0x7ff7c4a0146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 50, line 64: `cvtsi2ss xmm0, ebx`

*load X as a float*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0146e <main.main_Point>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a01472     <main.main_Point+4>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** It makes a float from the whole number 2. The result 2 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff7c4a0146e` and is now `0x7ff7c4a01472`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 50, line 65: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01472 <main.main_Point+4>:    call   0x7ff7c4a0162a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a01477     <main.main_Point+9>
  rbx 0x2                2                      r9  0x966b850          157726800            * eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3d0ef2c6, 0x0, 0x0, 0x0}, v2_double = {0x3d0ef2c6, 0x0}, v16_int8 = {0xc6, 0xf2, 0xe, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xf2c6, 0x3d0e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3d0ef2c6, 0x0, 0x0, 0x0}, v2_int64 = {0x3d0ef2c6, 0x0}, uint128 = 0x3d0ef2c6}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7ff2b1, 0x0, 0x0, 0x0}, v2_double = {0x3f7ff2b1, 0x0}, v16_int8 = {0xb1, 0xf2, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf2b1, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7ff2b1, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7ff2b1, 0x0}, uint128 = 0x3f7ff2b1}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3a9fb50f, 0x0, 0x0, 0x0}, v2_double = {0x3a9fb50f, 0x0}, v16_int8 = {0xf, 0xb5, 0x9f, 0x3a, 0x0 <repeats 12 times>}, v8_int16 = {0xb50f, 0x3a9f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3a9fb50f, 0x0, 0x0, 0x0}, v2_int64 = {0x3a9fb50f, 0x0}, uint128 = 0x3a9fb50f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.0348995. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7c4a01472` and is now `0x7ff7c4a01477`. The instruction is 5 bytes long (`e8 b3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 50, line 66: `mulss xmm0, [High]`

*as a number of pixels*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01477 <main.main_Point+9>:    mulss  xmm0,DWORD PTR [rip+0x119b8c]        # 0x7ff7c4b1b00b <High>
(gdb) x/4xb 0x7ff7c4b1b00b
0x7ff7c4b1b00b <High>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a0147f     <main.main_Point+17>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7c4b1b00b
0x7ff7c4b1b00b <High>:    0x00    0x00    0xf0    0x42
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4086039a, 0x0, 0x0, 0x0}, v2_double = {0x4086039a, 0x0}, v16_int8 = {0x9a, 0x3, 0x86, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4086039a, 0x0, 0x0, 0x0}, v2_int64 = {0x4086039a, 0x0}, uint128 = 0x4086039a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7c4b1b00b`. That is the place that we call `High`. It calculates with the lowest float of each register: 0.0348995 × 120 = 4.18794. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7c4a01477` and is now `0x7ff7c4a0147f`. The instruction is 8 bytes long (`f3 0f 59 05 8c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c4b1b00b` (`High`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 28 of 50, line 67: `movss xmm1, [Middle_Y]`

*load the middle*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0147f <main.main_Point+17>:    movss  xmm1,DWORD PTR [rip+0x119b80]        # 0x7ff7c4b1b007 <Middle_Y>
(gdb) x/4xb 0x7ff7c4b1b007
0x7ff7c4b1b007 <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a01487     <main.main_Point+25>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7c4b1b007
0x7ff7c4b1b007 <Middle_Y>:    0x00    0x00    0x48    0x43
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7c4b1b007`. That is the place that we call `Middle_Y`. It copies one float, 4 bytes, from the memory at `[Middle_Y]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7c4a0147f` and is now `0x7ff7c4a01487`. The instruction is 8 bytes long (`f3 0f 10 0d 80 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c4b1b007` (`Middle_Y`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 29 of 50, line 68: `subss xmm1, xmm0`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01487 <main.main_Point+25>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a0148b     <main.main_Point+29>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4086039a, 0x0, 0x0, 0x0}, v2_double = {0x4086039a, 0x0}, v16_int8 = {0x9a, 0x3, 0x86, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x39a, 0x4086, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4086039a, 0x0, 0x0, 0x0}, v2_int64 = {0x4086039a, 0x0}, uint128 = 0x4086039a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_double = {0x4343cfe3, 0x0}, v16_int8 = {0xe3, 0xcf, 0x43, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_int64 = {0x4343cfe3, 0x0}, uint128 = 0x4343cfe3}
```

- **What:** It calculates with the lowest float of each register: 200 − 4.18794 = 195.8121. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7c4a01487` and is now `0x7ff7c4a0148b`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 50, line 69: `cvtss2si r12d, xmm1`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0148b <main.main_Point+29>:    cvtss2si r12d,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a01490     <main.main_Point+34>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_double = {0x4343cfe3, 0x0}, v16_int8 = {0xe3, 0xcf, 0x43, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0xcfe3, 0x4343, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4343cfe3, 0x0, 0x0, 0x0}, v2_int64 = {0x4343cfe3, 0x0}, uint128 = 0x4343cfe3}
```

- **What:** It makes a whole number from the float 195.8121. It rounds to the nearest whole number, and `r12d` becomes 196.
- **Registers:**  `r12` was `0xc8` and is now `0xc4`. `rip` was `0x7ff7c4a0148b` and is now `0x7ff7c4a01490`. The instruction is 5 bytes long (`f3 44 0f 2d e1`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 50, line 70: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01490 <main.main_Point+34>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a01492     <main.main_Point+36>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `2`. Before, `ecx` held `0xc4d8b048`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7c4d8b048` and is now `0x2`. `rip` was `0x7ff7c4a01490` and is now `0x7ff7c4a01492`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 50, line 71: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01492 <main.main_Point+36>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x966b850          157726800            * rip    0x7ff7c4a01495     <main.main_Point+39>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x971cfd0          158453712              cs     0x33               51
* rdx 0xc4               196                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 196 (in hex `0xc4`). Before, `edx` held `0x966b850`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x966b850` and is now `0xc4`. `rip` was `0x7ff7c4a01492` and is now `0x7ff7c4a01495`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 50, line 72: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01495 <main.main_Point+39>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x4                4                    * rip    0x7ff7c4a0149b     <main.main_Point+45>
  rbx 0x2                2                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0xc4               196                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x966b850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x966b850` and is now `0x4`. `rip` was `0x7ff7c4a01495` and is now `0x7ff7c4a0149b`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 50, line 73: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0149b <main.main_Point+45>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7c4a014a1     <main.main_Point+51>
  rbx 0x2                2                    * r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0xc4               196                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x966b850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x966b850` and is now `0x4`. `rip` was `0x7ff7c4a0149b` and is now `0x7ff7c4a014a1`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 50, line 74: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014a1 <main.main_Point+51>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x4                4                    * rip    0x7ff7c4a014a9     <main.main_Point+59>
  rbx 0x2                2                      r9  0x4                4                      eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0xc4               196                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff7c4a014a1` and is now `0x7ff7c4a014a9`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe60`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 36 of 50, line 75: `call DrawRectangle`

*draw the point*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014a9 <main.main_Point+59>:    call   0x7ff7c4ab9190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x966b850          157726800            * rip    0x7ff7c4a014ae     <main.main_Point+64>
  rbx 0x2                2                    * r9  0x966b850          157726800              eflags 0x202              [ IF ]
* rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
* rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43440000, 0x0, 0x0, 0x0}, v2_double = {0x43440000, 0x0}, v16_int8 = {0x0, 0x0, 0x44, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4344, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43440000, 0x0, 0x0, 0x0}, v2_int64 = {0x43440000, 0x0}, uint128 = 0x43440000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4, 0x0, 0x0, 0x0}, v2_double = {0x4, 0x0}, v16_int8 = {0x4, 0x0 <repeats 15 times>}, v8_int16 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4, 0x0, 0x0, 0x0}, v2_int64 = {0x4, 0x0}, uint128 = 0x4}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x7ff7c4d8b048`. `rdx` was `0xc4` and is now `0x966b850`. `r8` was `0x4` and is now `0x966b850`. `r9` was `0x4` and is now `0x966b850`. `rip` was `0x7ff7c4a014a9` and is now `0x7ff7c4a014ae`. The instruction is 5 bytes long (`e8 e2 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 50, line 76: `add ebx, 2`

*two pixels to the right*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014ae <main.main_Point+64>:    add    ebx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a014b1     <main.main_Point+67>
* rbx 0x4                4                      r9  0x966b850          157726800              eflags 0x202              [ IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `ebx` held `2`. The processor calculates 2 + 2 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x2` and is now `0x4`. `rip` was `0x7ff7c4a014ae` and is now `0x7ff7c4a014b1`. The instruction is 3 bytes long (`83 c3 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 50, line 77: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014b1 <main.main_Point+67>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a014b7     <main.main_Point+73>
  rbx 0x4                4                      r9  0x966b850          157726800            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 640 (in hex `0x280`). Secretly it subtracts: 4 − 640 = -636. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c4a014b1` and is now `0x7ff7c4a014b7`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 50, line 78: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014b7 <main.main_Point+73>:    jb     0x7ff7c4a0146e <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x966b850          157726800            * rip    0x7ff7c4a0146e     <main.main_Point>
  rbx 0x4                4                      r9  0x966b850          157726800              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7c4d8b048     140702136184904        r10 0x971cfd0          158453712              cs     0x33               51
  rdx 0x966b850          157726800              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc4               196                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c4a014b7` and is now `0x7ff7c4a0146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+105
(gdb) continue
```

#### Step 40 of 50, line 79: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014b9 <main.main_Point+75>:    call   0x7ff7c4a037c4 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7c4a014be     <main.main_Point+80>
  rbx 0x280              640                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x792c10           7941136              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x342800           3418112                ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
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

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7c4d8b048` and is now `0x792c10`. `rdx` was `0x966b850` and is now `0x0`. `r8` was `0x966b850` and is now `0x0`. `r9` was `0x966b850` and is now `0x0`. `r10` was `0x971cfd0` and is now `0xc1f0`. `r11` was `0x246` and is now `0x342800`. `rip` was `0x7ff7c4a014b9` and is now `0x7ff7c4a014be`. The instruction is 5 bytes long (`e8 06 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 50, line 80: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014be <main.main_Point+80>:    jmp    0x7ff7c4a01463 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7c4a01463     <main.main_Next>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x792c10           7941136                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x342800           3418112                ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c4a014be` and is now `0x7ff7c4a01463`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 50, line 59: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff7c4a01463 <main.main_Next>:    call   0x7ff7c4a03785 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7c4a01468     <main.main_Next+5>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x792c10           7941136              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x342800           3418112                ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff7c4a01463` and is now `0x7ff7c4a01468`. The instruction is 5 bytes long (`e8 1d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 50, line 60: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7c4a01468 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7c4a0146a     <main.main_Next+7>
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x792c10           7941136                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x342800           3418112                ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7c4a01468` and is now `0x7ff7c4a0146a`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 50, line 61: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7c4a0146a <main.main_Next+7>:    je     0x7ff7c4a014c0 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7c4a014c0     <main.main_Close>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x792c10           7941136                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x342800           3418112                ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7c4a0146a` and is now `0x7ff7c4a014c0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 50, line 82: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014c0 <main.main_Close>:    call   0x7ff7c4a037d2 <Close_Screen>
(gdb) nexti
[Thread 22644.0xfe0 exited with code 0]
[Thread 22644.0x3b2c exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a014c5     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
* rdx 0x7ff7c4b34aa3     140702133734051      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x792c10` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff7c4b34aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff7c4b34aa3`. `r11` was `0x342800` and is now `0x246`. `rip` was `0x7ff7c4a014c0` and is now `0x7ff7c4a014c5`. The instruction is 5 bytes long (`e8 0d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 50, line 84: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014c5 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a014c7     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
  rdx 0x7ff7c4b34aa3     140702133734051        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7c4d93490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7c4a014c5` and is now `0x7ff7c4a014c7`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 50, line 85: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014c7 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a014cb     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
  rdx 0x7ff7c4b34aa3     140702133734051        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13f              319                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c4d93490
0x5ffe88:    0x00007ff7c4a010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c4b18100    0x00000000005ffedc
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 56 = 6291064 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe78`. `rip` was `0x7ff7c4a014c7` and is now `0x7ff7c4a014cb`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 50, line 86: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014cb <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a014cd     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
  rdx 0x7ff7c4b34aa3     140702133734051        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c4d93490    0x00007ff7c4a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c4b18100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x13f` and is now `0x1`. `rip` was `0x7ff7c4a014cb` and is now `0x7ff7c4a014cd`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 50, line 87: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014cd <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a014ce     <main.main_Pop_Regi…
* rbx 0x7ff7c4d93490     140702136218768        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
  rdx 0x7ff7c4b34aa3     140702133734051        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7c4a010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c4b18100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7c4d93490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x280` and is now `0x7ff7c4d93490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7c4a014cd` and is now `0x7ff7c4a014ce`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 d9 c4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 50, line 88: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7c4a014ce <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c4a010c9     <__tmainCRTStartup+…
  rbx 0x7ff7c4d93490     140702136218768        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7c4b34aa3     140702133734051        cs     0x33               51
  rdx 0x7ff7c4b34aa3     140702133734051        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758b90           7703440                es     0x2b               43
  rbp 0x7ff7c4d93498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x758720           7702304                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c4b18100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/15xb 0x7ff7c4b1b000
0x7ff7c4b1b000 <__data_start__>:    0x43    0x69    0x72    0x63    0x6c    0x65    0x00    0x00
0x7ff7c4b1b008 <Middle_Y+1>:    0x00    0x48    0x43    0x00    0x00    0xf0    0x42
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7c4a010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7c4a014ce` and is now `0x7ff7c4a010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 a0 c4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `table.asm`: the source code

```nasm
;
; FILE: table.asm
;
; DESCRIPTION:
; Shows sine and cosine of some angles.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern printf                                                   ; writes text on the screen
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %8.4f %8.4f", 10, 0                          ; angle, sine and cosine
Angles:
  dd        0.0, 30.0, 45.0, 60.0, 90.0                         ; degrees up to a quarter turn
  dd        135.0, 180.0, 270.0, 360.0                          ; and the rest of the circle
Angles_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Now:
  resd      1                                                   ; angle of this line
Up:
  resd      1                                                   ; its sine
Across:
  resd      1                                                   ; its cosine

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Prints a table of sine and cosine.
;
; @details The functions are our own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Angles]                                       ; begin with the first angle
.main_Next:
  mov       eax, [rbx]                                          ; load the angle
  mov       [Now], eax                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Sine                                                ; its sine
  movss     [Up], xmm0                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Across], xmm0                                      ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [Now]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Up]                                          ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Across]                                      ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next angle
  lea       rax, [Angles_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                         | **What it does**                                             |
| -------- | -------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`          | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Cosine`                  | `Cosine` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                  | `printf` is not in this file. The linker finds it in a library. |
| 18       | `extern Sine`                    | `Sine` is not in this file. The linker finds it in another file. |
| 20       | `global main`                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `section .data`                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Form:`                          | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 28       | `db "%5.0f %8.4f %8.4f", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Angles:`                        | A name for the memory that follows. In the code, `Angles` is the address of its first byte, and `[Angles]` is what lies there. |
| 30       | `dd 0.0, 30.0, 45.0, 60.0, 90.0` | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 31       | `dd 135.0, 180.0, 270.0, 360.0`  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 32       | `Angles_End:`                    | A name for the memory that follows. In the code, `Angles_End` is the address of its first byte, and `[Angles_End]` is what lies there. |
| 38       | `section .bss`                   | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 39       | `Now:`                           | A name for the memory that follows. In the code, `Now` is the address of its first byte, and `[Now]` is what lies there. |
| 40       | `resd 1`                         | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 41       | `Up:`                            | A name for the memory that follows. In the code, `Up` is the address of its first byte, and `[Up]` is what lies there. |
| 42       | `resd 1`                         | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 43       | `Across:`                        | A name for the memory that follows. In the code, `Across` is the address of its first byte, and `[Across]` is what lies there. |
| 44       | `resd 1`                         | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 50       | `section .text`                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                          | The function `main` begins here. What it does: Prints a table of sine and cosine. |
| 61       | `.main_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 32`                    | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rbx, [Angles]`              | It works out the address of `Angles` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.main_Next:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 66       | `mov eax, [rbx]`                 | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 67       | `mov [Now], eax`                 | It copies the number in `eax` into the memory at the place that is called `Now` (4 bytes). The old number there is gone. No flag changes. |
| 68       | `movss xmm0, [rbx]`              | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 69       | `call Sine`                      | It calls the function `Sine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Sine`. When `Sine` is done, its `ret` comes back to the next line. What `Sine` does: Calculates the sine of an angle. |
| 70       | `movss [Up], xmm0`               | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Up`. No flag changes. |
| 71       | `movss xmm0, [rbx]`              | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 72       | `call Cosine`                    | It calls the function `Cosine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Cosine`. When `Cosine` is done, its `ret` comes back to the next line. What `Cosine` does: Calculates the cosine of an angle. |
| 73       | `movss [Across], xmm0`           | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Across`. No flag changes. |
| 74       | `lea rcx, [Form]`                | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `cvtss2sd xmm1, [Now]`           | It makes a double from the float: it takes the number in memory at the place that is called `Now` and puts the result into `xmm1`. No flag changes. |
| 76       | `movq rdx, xmm1`                 | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 77       | `cvtss2sd xmm2, [Up]`            | It makes a double from the float: it takes the number in memory at the place that is called `Up` and puts the result into `xmm2`. No flag changes. |
| 78       | `movq r8, xmm2`                  | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 79       | `cvtss2sd xmm3, [Across]`        | It makes a double from the float: it takes the number in memory at the place that is called `Across` and puts the result into `xmm3`. No flag changes. |
| 80       | `movq r9, xmm3`                  | It copies 64 bits from `xmm3` into `r9`, just as they are. Nothing is converted. No flag changes. |
| 81       | `call printf`                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 82       | `add rbx, 4`                     | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 83       | `lea rax, [Angles_End]`          | It works out the address of `Angles_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 84       | `cmp rbx, rax`                   | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 85       | `jb .main_Next`                  | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 86       | `.main_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 87       | `xor eax, eax`                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 88       | `add rsp, 32`                    | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 89       | `pop rbx`                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 90       | `ret`                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `table` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK072
PS> ..\engine\build.ps1 table
Built: table.exe
PS> gdb -q .\table.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6d0761450 in main ()
(gdb) x/i $rip
=> 0x7ff6d0761450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 72 table
```

#### Step 1 of 187, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d0761450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d0af35f0     140698039825904        r8  0x7ae7e0           8054752              * rip    0x7ff6d0761451     <main+1>
  rbx 0x7ff6d0af34b0     140698039825584        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6d0878100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6d0af34b0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6d0761450` and is now `0x7ff6d0761451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `b0 34 af d0 f6 7f 00 00`. As a number that is `0x7ff6d0af34b0`.

#### Step 2 of 187, line 63: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d0761451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d0af35f0     140698039825904        r8  0x7ae7e0           8054752              * rip    0x7ff6d0761455     <main+5>
  rbx 0x7ff6d0af34b0     140698039825584        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6d0761451` and is now `0x7ff6d0761455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 187, line 64: `lea rbx, [Angles]`

*begin with the first angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761455 <main+5>:    lea    rbx,[rip+0x119bb7]        # 0x7ff6d087b013 <Angles>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d0af35f0     140698039825904        r8  0x7ae7e0           8054752              * rip    0x7ff6d076145c     <main.main_Next>
* rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b013` goes into `rbx`. This is the address of `Angles`.
- **Registers:**  `rbx` was `0x7ff6d0af34b0` and is now `0x7ff6d087b013`. `rip` was `0x7ff6d0761455` and is now `0x7ff6d076145c`. The instruction is 7 bytes long (`48 8d 1d b7 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b013`. That is the address: `0x7ff6d087b013`. That is the place that we call `Angles`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0`. Before, `eax` held `0xd0af35f0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d0af35f0` and is now `0x0`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b013` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 5 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6d08d0030`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 6 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b013`. That is the address: `0x7ff6d087b013`. That is the place that we call `Angles`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b013` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 7 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6d08d0034`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 9 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b013
0x7ff6d087b013 <Angles>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b013`. That is the address: `0x7ff6d087b013`. That is the place that we call `Angles`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b013` (`Angles`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 10 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 1.000004.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `00 00 00 00` and are now `1e 00 80 3f`. The lowest byte stands first. As a float that is 1.000004.

#### Step 12 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x7a8a50           8030800                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x7a8a50` and is now `0x0`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ae7e0           8054752              * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 16 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x0                0                    * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ae7e0` and is now `0x0`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b013     140698037235731        r9  0x7a9ba8           8035240                eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float 1.000004. The result is 1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `1e 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.000004.

#### Step 18 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b013     140698037235731      * r9  0x3ff00003c0000000 4607182434906144768    eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0xffa6060a4561     281088530990433        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d0af34b0
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3ff00003c0000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x7a9ba8` and is now `0x3ff00003c0000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b013     140698037235731      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa6d77903, 0xbd886dd0, 0x0, 0x0}, v2_double = {0xbd886dd0a6d77903, 0x0}, v16_int8 = {0x3, 0x79, 0xd7, 0xa6, 0xd0, 0x6d, 0x88, 0xbd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa6d77903, 0xbd886dd0, 0x0, 0x0}, v2_int64 = {0xbd886dd0a6d77903, 0x0}, uint128 = 0xbd886dd0a6d77903}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_double = {0x38045e2628bed2db, 0x0}, v16_int8 = {0xdb, 0xd2, 0xbe, 0x28, 0x26, 0x5e, 0x4, 0x38, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_int64 = {0x38045e2628bed2db, 0x0}, uint128 = 0x38045e2628bed2db}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_double = {0x3eba0ec080000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0xc0, 0xe, 0xba, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_int64 = {0x3eba0ec080000000, 0x0}, uint128 = 0x3eba0ec080000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_double = {0xbc55acb6178f7163, 0x0}, v16_int8 = {0x63, 0x71, 0x8f, 0x17, 0xb6, 0xac, 0x55, 0xbc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_int64 = {0xbc55acb6178f7163, 0x0}, uint128 = 0xbc55acb6178f7163}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_double = {0x377747051400af78, 0x0}, v16_int8 = {0x78, 0xaf, 0x0, 0x14, 0x5, 0x47, 0x77, 0x37, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_int64 = {0x377747051400af78, 0x0}, uint128 = 0x377747051400af78}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x3ff00003c0000000` and is now `0x2042`. `r10` was `0xffa6060a4561` and is now `0x5ff880`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 19 of the 187 steps of `table`.** You find all of them in the extra book [51-angles.pdf](../textbook/steps/51-angles.pdf).

The other steps follow in [Week 73a](../WEEK073/WEEK073a.md).

---

## More Programs

The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) shows the steps of the other programs of this chapter, too: `broken` (52), `fixed` (50), `hand` (65), `radar` (103), `spiral` (74), `walker` (124).

[Back to Week 72](WEEK072.md)
