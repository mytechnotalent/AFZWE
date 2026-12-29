# Week 96a: Every Line and Every Step in GDB

This is the second notebook of [Week 96](WEEK096.md), *Sound and Music: Numbers That You Can Hear*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `scope.asm`: the source code

```nasm
;
; FILE: scope.asm
;
; DESCRIPTION:
; Shows a sound of the game as a picture.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Read_Sound                                               ; reads the samples of a sound
extern Show_Picture                                             ; shows the finished picture
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Scope", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
  align     8                                                   ; begin at a multiple of 8
My_Sound:
  dq        "DSPISTOL"                                          ; name of the sound

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a sound as a line.
;
; @details Each sample becomes one box. Silence is in the middle.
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
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  mov       rcx, [My_Sound]                                     ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin at the left edge
.main_Sample:
  imul      eax, ebx, 8                                         ; eight samples for one column
  cmp       eax, [Sound_Wave]                                   ; is there such a sample?
  jae       .main_Column                                        ; branch if not
  mov       r10, [Sound_Wave+16]                                ; load address of the samples
  movzx     r12d, byte [r10+rax]                                ; load the sample
  sub       r12d, 128                                           ; silence is 128, so now it is 0
  neg       r12d                                                ; the window counts down
  add       r12d, HEIGHT/2                                      ; around the middle
  mov       dword [rsp+32], GREEN                               ; load the color
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 2                                              ; load the width
  mov       r9d, 3                                              ; load the height
  call      DrawRectangle                                       ; draw the sample
.main_Column:
  inc       ebx                                                 ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Sample                                        ; repeat for the whole width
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

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`          | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 20       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern Read_Sound`             | `Read_Sound` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Sound_Wave`             | `Sound_Wave` is not in this file. The linker finds it in a library. |
| 25       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 31       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 33       | `db "Scope", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 34       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 35       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `align 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 37       | `My_Sound:`                     | A name for the memory that follows. In the code, `My_Sound` is the address of its first byte, and `[My_Sound]` is what lies there. |
| 38       | `dq "DSPISTOL"`                 | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 44       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                         | The function `main` begins here. What it does: Draws a sound as a line. |
| 55       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 61       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 63       | `mov rcx, [My_Sound]`           | It goes to the memory at the place that is called `My_Sound`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 64       | `call Read_Sound`               | It calls the function `Read_Sound`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Sound`. When `Read_Sound` is done, its `ret` comes back to the next line. What `Read_Sound` does: Reads the samples of a sound. |
| 65       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 67       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 69       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `xor ebx, ebx`                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 72       | `.main_Sample:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Sample`. |
| 73       | `imul eax, ebx, 8`              | It multiplies the number in `ebx` by 8 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 74       | `cmp eax, [Sound_Wave]`         | It compares the number in `eax` (4 bytes) with the number in memory at the place that is called `Sound_Wave`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 75       | `jae .main_Column`              | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 76       | `mov r10, [Sound_Wave+16]`      | It goes to the memory at the address of `Sound_Wave` plus 16, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 77       | `movzx r12d, byte [r10+rax]`    | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 78       | `sub r12d, 128`                 | It subtracts the number 128 from `r12d` (4 bytes). The difference stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 79       | `neg r12d`                      | It turns the sign of `r12d` around: 5 becomes -5, and -5 becomes 5. Writing to `r12d` sets the upper half of `r12` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 80       | `add r12d, HEIGHT/2`            | It adds the number `HEIGHT/2` to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 81       | `mov dword [rsp+32], GREEN`     | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 82       | `mov ecx, ebx`                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 83       | `mov edx, r12d`                 | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 84       | `mov r8d, 2`                    | It puts the number 2 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 85       | `mov r9d, 3`                    | It puts the number 3 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 86       | `call DrawRectangle`            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 87       | `.main_Column:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 88       | `inc ebx`                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 89       | `cmp ebx, WIDTH`                | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 90       | `jb .main_Sample`               | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Sample`. If no, it simply goes on with the next line. |
| 91       | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 92       | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 93       | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 94       | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 95       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 96       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 98       | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `scope` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK096
PS> ..\engine\build.ps1 scope
Built: scope.exe
PS> gdb -q .\scope.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7fd851450 in main ()
(gdb) x/i $rip
=> 0x7ff7fd851450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 96 scope
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 60, line 56: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd851450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7fdbe35d0     140703090750928        r8  0x6df7a0           7206816              * rip    0x7ff7fd851451     <main+1>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x689bd366cb05     115018475948805        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7fdbe3490    0x00007ff7fd8510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7fd968100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7fdbe3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7fd851450` and is now `0x7ff7fd851451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 be fd f7 7f 00 00`. As a number that is `0x7ff7fdbe3490`.

#### Step 2 of 60, line 57: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd851451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7fdbe35d0     140703090750928        r8  0x6df7a0           7206816              * rip    0x7ff7fd851453     <main+3>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x689bd366cb05     115018475948805        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7fdbe3490
0x5ffe88:    0x00007ff7fd8510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7fd968100    0x00000000005ffedc
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7fd851451` and is now `0x7ff7fd851453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 60, line 58: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd851453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff7fdbe35d0     140703090750928        r8  0x6df7a0           7206816              * rip    0x7ff7fd851457     <main+7>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x6d9d58           7183704              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x689bd366cb05     115018475948805        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff7fd851453` and is now `0x7ff7fd851457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 60, line 59: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7fd851457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff7fd96b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7fdbe35d0     140703090750928        r8  0x6df7a0           7206816              * rip    0x7ff7fd85145e     <main+14>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x6d9d58           7183704                eflags 0x202              [ IF ]
* rcx 0x7ff7fd96b000     140703088160768        r10 0x689bd366cb05     115018475948805        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7fd96b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7fd96b000`. `rip` was `0x7ff7fd851457` and is now `0x7ff7fd85145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 60, line 60: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7fd85145e <main+14>:    call   0x7ff7fd853780 <Open_Screen>
(gdb) nexti
[New Thread 17432.0x431c]
[New Thread 17432.0x2cdc]
[New Thread 17432.0x5794]
[New Thread 17432.0x63cc]
[Thread 17432.0x63cc exited with code 0]
[New Thread 17432.0x4d8c]
[New Thread 17432.0x5f98]
[New Thread 17432.0x3730]
[New Thread 17432.0x2718]
[Thread 17432.0x2718 exited with code 0]
[Thread 17432.0x4d8c exited with code 1]
[New Thread 17432.0x2c28]
[New Thread 17432.0x4264]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7fd851463     <main+19>
  rbx 0x7ff7fdbe3490     140703090750608      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7fdbe35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7fd96b000` and is now `0x3c`. `rdx` was `0x6d8c00` and is now `0x71c18690`. `r8` was `0x6df7a0` and is now `0xe3830d20`. `r9` was `0x6d9d58` and is now `0xbeeb8da01859f727`. `r10` was `0x689bd366cb05` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7fd85145e` and is now `0x7ff7fd851463`. The instruction is 5 bytes long (`e8 1d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 60, line 61: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7fd851463 <main+19>:    lea    rcx,[rip+0x119b9c]        # 0x7ff7fd96b006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7fd85146a     <main+26>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x7ff7fd96b006     140703088160774        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7fd96b006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff7fd96b006`. `rip` was `0x7ff7fd851463` and is now `0x7ff7fd85146a`. The instruction is 7 bytes long (`48 8d 0d 9c 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 60, line 62: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff7fd85146a <main+26>:    call   0x7ff7fd854a3c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85146f     <main+31>
  rbx 0x7ff7fdbe3490     140703090750608      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0xcd0a461          215000161            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff7fd96b006` and is now `0xcd0a461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7fd85146a` and is now `0x7ff7fd85146f`. The instruction is 5 bytes long (`e8 cd 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 60, line 63: `mov rcx, [My_Sound]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7fd85146f <main+31>:    mov    rcx,QWORD PTR [rip+0x119baa]        # 0x7ff7fd96b020 <My_Sound>
(gdb) x/8xb 0x7ff7fd96b020
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851476     <main+38>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x4c4f545349505344 5498706386731684676    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff7fd96b020
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7fd96b020`. That is the place that we call `My_Sound`. It copies 8 bytes from the memory at `[My_Sound]` into `rcx`. The number is `0x4c4f545349505344`. Before, `rcx` held `0xcd0a461`. That old number is gone now. The memory at `[My_Sound]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xcd0a461` and is now `0x4c4f545349505344`. `rip` was `0x7ff7fd85146f` and is now `0x7ff7fd851476`. The instruction is 7 bytes long (`48 8b 0d aa 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7fd96b020` (`My_Sound`): `44 53 50 49 53 54 4f 4c`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c4f545349505344`.

#### Step 9 of 60, line 64: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x7ff7fd851476 <main+38>:    call   0x7ff7fd853bb0 <Read_Sound>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85147b     <main+43>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676  * r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x10000            65536                * r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0xba730bc`. `r11` was `0x0` and is now `0x2b12`. `rip` was `0x7ff7fd851476` and is now `0x7ff7fd85147b`. The instruction is 5 bytes long (`e8 35 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 60, line 65: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff7fd85147b <main+43>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85147d     <main+45>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676    r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x10000            65536                  r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7fd85147b` and is now `0x7ff7fd85147d`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 60, line 66: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7fd85147d <main+45>:    je     0x7ff7fd8514e1 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85147f     <main.main_Next>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676    r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x10000            65536                  r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7fd85147d` and is now `0x7ff7fd85147f`. The instruction is 2 bytes long (`74 62`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 60, line 68: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7fd85147f <main.main_Next>:    call   0x7ff7fd8537a5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851484     <main.main_Next+5>
  rbx 0x7ff7fdbe3490     140703090750608      * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x4c4f545349505344` and is now `0x5ffdb0`. `rdx` was `0x10000` and is now `0x0`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xba730bc` and is now `0x0`. `r11` was `0x2b12` and is now `0x246`. `rip` was `0x7ff7fd85147f` and is now `0x7ff7fd851484`. The instruction is 5 bytes long (`e8 21 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 60, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7fd851484 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851486     <main.main_Next+7>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7fd851484` and is now `0x7ff7fd851486`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 60, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7fd851486 <main.main_Next+7>:    je     0x7ff7fd8514e1 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851488     <main.main_Next+9>
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7fd851486` and is now `0x7ff7fd851488`. The instruction is 2 bytes long (`74 59`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 60, line 71: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x7ff7fd851488 <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85148a     <main.main_Sample>
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xfdbe3490` (with a sign that is -37866352).
- **Registers:**  `rbx` was `0x7ff7fdbe3490` and is now `0x0`. `rip` was `0x7ff7fd851488` and is now `0x7ff7fd85148a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 60, line 73: `imul eax, ebx, 8`

*eight samples for one column*

```text
(gdb) x/i $rip
=> 0x7ff7fd85148a <main.main_Sample>:    imul   eax,ebx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85148d     <main.main_Sample+3>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It multiplies with a sign: 0 × 8 = 0. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7fd85148a` and is now `0x7ff7fd85148d`. The instruction is 3 bytes long (`6b c3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 60, line 74: `cmp eax, [Sound_Wave]`

*is there such a sample?*

```text
(gdb) x/i $rip
=> 0x7ff7fd85148d <main.main_Sample+3>:    cmp    eax,DWORD PTR [rip+0x317d45]        # 0x7ff7fdb691d8 <Sound_Wave>
(gdb) x/4xb 0x7ff7fdb691d8
0x7ff7fdb691d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851493     <main.main_Sample+9>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7fdb691d8
0x7ff7fdb691d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7fdb691d8`. `cmp` compares `eax`, which holds `0`, with the memory at `[Sound_Wave]`, which holds 11026 (in hex `0x2b12`). Secretly it subtracts: 0 − 11026 = -11026. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7fd85148d` and is now `0x7ff7fd851493`. The instruction is 6 bytes long (`3b 05 45 7d 31 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7fdb691d8`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 18 of 60, line 75: `jae .main_Column`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7fd851493 <main.main_Sample+9>:    jae    0x7ff7fd8514d0 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd851495     <main.main_Sample+1…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7fd851493` and is now `0x7ff7fd851495`. The instruction is 2 bytes long (`73 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 60, line 76: `mov r10, [Sound_Wave+16]`

*load address of the samples*

```text
(gdb) x/i $rip
=> 0x7ff7fd851495 <main.main_Sample+11>:    mov    r10,QWORD PTR [rip+0x317d4c]        # 0x7ff7fdb691e8 <Sound_Wave+16>
(gdb) x/8xb 0x7ff7fdb691e8
0x7ff7fdb691e8 <Sound_Wave+16>:    0xbc    0x30    0xa7    0x0b    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd85149c     <main.main_Sample+1…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864              * r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff7fdb691e8
0x7ff7fdb691e8 <Sound_Wave+16>:    0xbc    0x30    0xa7    0x0b    0x00    0x00    0x00    0x00
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7fdb691e8`. It copies 8 bytes from the memory at `[Sound_Wave+16]` into `r10`. The number is 195506364 (in hex `0xba730bc`). Before, `r10` held `0`. That old number is gone now. The memory at `[Sound_Wave+16]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x0` and is now `0xba730bc`. `rip` was `0x7ff7fd851495` and is now `0x7ff7fd85149c`. The instruction is 7 bytes long (`4c 8b 15 4c 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7fdb691e8`: `bc 30 a7 0b 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 195506364 (in hex `0xba730bc`).

#### Step 20 of 60, line 77: `movzx r12d, byte [r10+rax]`

*load the sample*

```text
(gdb) x/i $rip
=> 0x7ff7fd85149c <main.main_Sample+18>:    movzx  r12d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0xba730bc
0xba730bc:    0x91
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514a1     <main.main_Sample+2…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x91               145                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba730bc
0xba730bc:    0x91
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `r10` holds 195506364 (in hex `0xba730bc`) and `rax` holds `0`. It calculates `r10+rax` and gets `0xba730bc`. It takes the small number `0x91` (with a sign that is -111) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 145 (in hex `0x91`).
- **Registers:**  `r12` was `0x1` and is now `0x91`. `rip` was `0x7ff7fd85149c` and is now `0x7ff7fd8514a1`. The instruction is 5 bytes long (`45 0f b6 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba730bc`: `91`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 60, line 78: `sub r12d, 128`

*silence is 128, so now it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514a1 <main.main_Sample+23>:    sub    r12d,0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514a8     <main.main_Sample+3…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x11               17                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held 145 (in hex `0x91`). The processor calculates 145 − 128 = 17 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x91` and is now `0x11`. `rip` was `0x7ff7fd8514a1` and is now `0x7ff7fd8514a8`. The instruction is 7 bytes long (`41 81 ec 80 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 60, line 79: `neg r12d`

*the window counts down*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514a8 <main.main_Sample+30>:    neg    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514ab     <main.main_Sample+3…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xffffffef         4294967279             ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It turns the sign around: 0 − 17 = -17.
- **Registers:**  `r12` was `0x11` and is now `0xffffffef`. `rip` was `0x7ff7fd8514a8` and is now `0x7ff7fd8514ab`. The instruction is 3 bytes long (`41 f7 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 60, line 80: `add r12d, HEIGHT/2`

*around the middle*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ab <main.main_Sample+33>:    add    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514b2     <main.main_Sample+4…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x217              [ CF PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held `0xffffffef` (with a sign that is -17). The processor calculates -17 + 200 = 183 and puts the result into `r12d`.
- **Registers:**  `r12` was `0xffffffef` and is now `0xb7`. `rip` was `0x7ff7fd8514ab` and is now `0x7ff7fd8514b2`. The instruction is 7 bytes long (`41 81 c4 c8 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 60, line 81: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514b2 <main.main_Sample+40>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514ba     <main.main_Sample+4…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x217              [ CF PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7fd8514b2` and is now `0x7ff7fd8514ba`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 25 of 60, line 82: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ba <main.main_Sample+48>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514bc     <main.main_Sample+5…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x217              [ CF PF AF IF ]
* rcx 0x0                0                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x0`. `rip` was `0x7ff7fd8514ba` and is now `0x7ff7fd8514bc`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 60, line 83: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514bc <main.main_Sample+50>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514bf     <main.main_Sample+5…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0xba730bc          195506364              cs     0x33               51
* rdx 0xb7               183                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 183 (in hex `0xb7`). Before, `edx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb7`. `rip` was `0x7ff7fd8514bc` and is now `0x7ff7fd8514bf`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 60, line 84: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514bf <main.main_Sample+53>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x2                2                    * rip    0x7ff7fd8514c5     <main.main_Sample+5…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0xb7               183                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff7fd8514bf` and is now `0x7ff7fd8514c5`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 60, line 85: `mov r9d, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514c5 <main.main_Sample+59>:    mov    r9d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x2                2                    * rip    0x7ff7fd8514cb     <main.main_Sample+6…
  rbx 0x0                0                    * r9  0x3                3                      eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0xb7               183                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `3` into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x3`. `rip` was `0x7ff7fd8514c5` and is now `0x7ff7fd8514cb`. The instruction is 6 bytes long (`41 b9 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 60, line 86: `call DrawRectangle`

*draw the sample*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514cb <main.main_Sample+65>:    call   0x7ff7fd909190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x96138b0          157366448            * rip    0x7ff7fd8514d0     <main.main_Column>
  rbx 0x0                0                    * r9  0x96138b0          157366448            * eflags 0x202              [ IF ]
* rcx 0x7ff7fdbdb048     140703090716744      * r10 0x969a000          157917184              cs     0x33               51
* rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x0` and is now `0x7ff7fdbdb048`. `rdx` was `0xb7` and is now `0x96138b0`. `r8` was `0x2` and is now `0x96138b0`. `r9` was `0x3` and is now `0x96138b0`. `r10` was `0xba730bc` and is now `0x969a000`. `rip` was `0x7ff7fd8514cb` and is now `0x7ff7fd8514d0`. The instruction is 5 bytes long (`e8 c0 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 60, line 88: `inc ebx`

*go to the right*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d0 <main.main_Column>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514d2     <main.main_Column+2>
* rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x202              [ IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff7fd8514d0` and is now `0x7ff7fd8514d2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 60, line 89: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d2 <main.main_Column+2>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514d8     <main.main_Column+8>
  rbx 0x1                1                      r9  0x96138b0          157366448            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 640 (in hex `0x280`). Secretly it subtracts: 1 − 640 = -639. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7fd8514d2` and is now `0x7ff7fd8514d8`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 60, line 90: `jb .main_Sample`

*repeat for the whole width*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d8 <main.main_Column+8>:    jb     0x7ff7fd85148a <main.main_Sample>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd85148a     <main.main_Sample>
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Sample`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7fd8514d8` and is now `0x7ff7fd85148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 60, line 73: `imul eax, ebx, 8`

*eight samples for one column*

```text
(gdb) x/i $rip
=> 0x7ff7fd85148a <main.main_Sample>:    imul   eax,ebx,0x8
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd85148d     <main.main_Sample+3>
  rbx 0x1                1                      r9  0x96138b0          157366448            * eflags 0x202              [ IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It multiplies with a sign: 1 × 8 = 8. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x8`. `rip` was `0x7ff7fd85148a` and is now `0x7ff7fd85148d`. The instruction is 3 bytes long (`6b c3 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 60, line 74: `cmp eax, [Sound_Wave]`

*is there such a sample?*

```text
(gdb) x/i $rip
=> 0x7ff7fd85148d <main.main_Sample+3>:    cmp    eax,DWORD PTR [rip+0x317d45]        # 0x7ff7fdb691d8 <Sound_Wave>
(gdb) x/4xb 0x7ff7fdb691d8
0x7ff7fdb691d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd851493     <main.main_Sample+9>
  rbx 0x1                1                      r9  0x96138b0          157366448            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff7fdb691d8
0x7ff7fdb691d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7fdb691d8`. `cmp` compares `eax`, which holds `8`, with the memory at `[Sound_Wave]`, which holds 11026 (in hex `0x2b12`). Secretly it subtracts: 8 − 11026 = -11018. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7fd85148d` and is now `0x7ff7fd851493`. The instruction is 6 bytes long (`3b 05 45 7d 31 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7fdb691d8`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 35 of 60, line 75: `jae .main_Column`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7fd851493 <main.main_Sample+9>:    jae    0x7ff7fd8514d0 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd851495     <main.main_Sample+1…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was above or equal, without a sign? That is so when CF is 0. Right now `CF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7fd851493` and is now `0x7ff7fd851495`. The instruction is 2 bytes long (`73 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 60, line 76: `mov r10, [Sound_Wave+16]`

*load address of the samples*

```text
(gdb) x/i $rip
=> 0x7ff7fd851495 <main.main_Sample+11>:    mov    r10,QWORD PTR [rip+0x317d4c]        # 0x7ff7fdb691e8 <Sound_Wave+16>
(gdb) x/8xb 0x7ff7fdb691e8
0x7ff7fdb691e8 <Sound_Wave+16>:    0xbc    0x30    0xa7    0x0b    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd85149c     <main.main_Sample+1…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744      * r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xb7               183                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff7fdb691e8
0x7ff7fdb691e8 <Sound_Wave+16>:    0xbc    0x30    0xa7    0x0b    0x00    0x00    0x00    0x00
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7fdb691e8`. It copies 8 bytes from the memory at `[Sound_Wave+16]` into `r10`. The number is 195506364 (in hex `0xba730bc`). Before, `r10` held `0x969a000`. That old number is gone now. The memory at `[Sound_Wave+16]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x969a000` and is now `0xba730bc`. `rip` was `0x7ff7fd851495` and is now `0x7ff7fd85149c`. The instruction is 7 bytes long (`4c 8b 15 4c 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7fdb691e8`: `bc 30 a7 0b 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 195506364 (in hex `0xba730bc`).

#### Step 37 of 60, line 77: `movzx r12d, byte [r10+rax]`

*load the sample*

```text
(gdb) x/i $rip
=> 0x7ff7fd85149c <main.main_Sample+18>:    movzx  r12d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0xba730c4
0xba730c4:    0x7c
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514a1     <main.main_Sample+2…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x7c               124                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba730c4
0xba730c4:    0x7c
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `r10` holds 195506364 (in hex `0xba730bc`) and `rax` holds `8`. It calculates `r10+rax` and gets `0xba730c4`. It takes the small number 124 (in hex `0x7c`) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 124 (in hex `0x7c`).
- **Registers:**  `r12` was `0xb7` and is now `0x7c`. `rip` was `0x7ff7fd85149c` and is now `0x7ff7fd8514a1`. The instruction is 5 bytes long (`45 0f b6 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba730c4`: `7c`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 60, line 78: `sub r12d, 128`

*silence is 128, so now it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514a1 <main.main_Sample+23>:    sub    r12d,0x80
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514a8     <main.main_Sample+3…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xfffffffc         4294967292             ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held 124 (in hex `0x7c`). The processor calculates 124 − 128 = -4 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x7c` and is now `0xfffffffc`. `rip` was `0x7ff7fd8514a1` and is now `0x7ff7fd8514a8`. The instruction is 7 bytes long (`41 81 ec 80 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 60, line 79: `neg r12d`

*the window counts down*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514a8 <main.main_Sample+30>:    neg    r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514ab     <main.main_Sample+3…
  rbx 0x1                1                      r9  0x96138b0          157366448            * eflags 0x213              [ CF AF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It turns the sign around: 0 − -4 = 4.
- **Registers:**  `r12` was `0xfffffffc` and is now `0x4`. `rip` was `0x7ff7fd8514a8` and is now `0x7ff7fd8514ab`. The instruction is 3 bytes long (`41 f7 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 60, line 80: `add r12d, HEIGHT/2`

*around the middle*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ab <main.main_Sample+33>:    add    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514b2     <main.main_Sample+4…
  rbx 0x1                1                      r9  0x96138b0          157366448            * eflags 0x206              [ PF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `r12d` held `4`. The processor calculates 4 + 200 = 204 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x4` and is now `0xcc`. `rip` was `0x7ff7fd8514ab` and is now `0x7ff7fd8514b2`. The instruction is 7 bytes long (`41 81 c4 c8 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 60, line 81: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514b2 <main.main_Sample+40>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514ba     <main.main_Sample+4…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x206              [ PF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x39    0xff    0x88    0xff
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff7fd8514b2` and is now `0x7ff7fd8514ba`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe60`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 42 of 60, line 82: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ba <main.main_Sample+48>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514bc     <main.main_Sample+5…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0xfdbdb048`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7fdbdb048` and is now `0x1`. `rip` was `0x7ff7fd8514ba` and is now `0x7ff7fd8514bc`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 60, line 83: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514bc <main.main_Sample+50>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514bf     <main.main_Sample+5…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xba730bc          195506364              cs     0x33               51
* rdx 0xcc               204                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 204 (in hex `0xcc`). Before, `edx` held `0x96138b0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x96138b0` and is now `0xcc`. `rip` was `0x7ff7fd8514bc` and is now `0x7ff7fd8514bf`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 60, line 84: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514bf <main.main_Sample+53>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x8                8                    * r8  0x2                2                    * rip    0x7ff7fd8514c5     <main.main_Sample+5…
  rbx 0x1                1                      r9  0x96138b0          157366448              eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0xcc               204                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x96138b0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x96138b0` and is now `0x2`. `rip` was `0x7ff7fd8514bf` and is now `0x7ff7fd8514c5`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 60, line 85: `mov r9d, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514c5 <main.main_Sample+59>:    mov    r9d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x2                2                    * rip    0x7ff7fd8514cb     <main.main_Sample+6…
  rbx 0x1                1                    * r9  0x3                3                      eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xba730bc          195506364              cs     0x33               51
  rdx 0xcc               204                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It puts the number `3` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x96138b0`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x96138b0` and is now `0x3`. `rip` was `0x7ff7fd8514c5` and is now `0x7ff7fd8514cb`. The instruction is 6 bytes long (`41 b9 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 60, line 86: `call DrawRectangle`

*draw the sample*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514cb <main.main_Sample+65>:    call   0x7ff7fd909190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x96138b0          157366448            * rip    0x7ff7fd8514d0     <main.main_Column>
  rbx 0x1                1                    * r9  0x96138b0          157366448            * eflags 0x202              [ IF ]
* rcx 0x7ff7fdbdb048     140703090716744      * r10 0x969a000          157917184              cs     0x33               51
* rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x8` and is now `0x1`. `rcx` was `0x1` and is now `0x7ff7fdbdb048`. `rdx` was `0xcc` and is now `0x96138b0`. `r8` was `0x2` and is now `0x96138b0`. `r9` was `0x3` and is now `0x96138b0`. `r10` was `0xba730bc` and is now `0x969a000`. `rip` was `0x7ff7fd8514cb` and is now `0x7ff7fd8514d0`. The instruction is 5 bytes long (`e8 c0 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 60, line 88: `inc ebx`

*go to the right*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d0 <main.main_Column>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514d2     <main.main_Column+2>
* rbx 0x2                2                      r9  0x96138b0          157366448              eflags 0x202              [ IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff7fd8514d0` and is now `0x7ff7fd8514d2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 60, line 89: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d2 <main.main_Column+2>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd8514d8     <main.main_Column+8>
  rbx 0x2                2                      r9  0x96138b0          157366448            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 640 (in hex `0x280`). Secretly it subtracts: 2 − 640 = -638. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7fd8514d2` and is now `0x7ff7fd8514d8`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 60, line 90: `jb .main_Sample`

*repeat for the whole width*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514d8 <main.main_Column+8>:    jb     0x7ff7fd85148a <main.main_Sample>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x96138b0          157366448            * rip    0x7ff7fd85148a     <main.main_Sample>
  rbx 0x2                2                      r9  0x96138b0          157366448              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7fdbdb048     140703090716744        r10 0x969a000          157917184              cs     0x33               51
  rdx 0x96138b0          157366448              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xcc               204                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Sample`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7fd8514d8` and is now `0x7ff7fd85148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+138
(gdb) continue
```

#### Step 50 of 60, line 91: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514da <main.main_Column+10>:    call   0x7ff7fd8537e4 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7fd8514df     <main.main_Column+1…
  rbx 0x280              640                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7118c0           7411904              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x2a6800           2779136                ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7fdbdb048` and is now `0x7118c0`. `rdx` was `0x96138b0` and is now `0x0`. `r8` was `0x96138b0` and is now `0x0`. `r9` was `0x96138b0` and is now `0x0`. `r10` was `0x969a000` and is now `0xc1f0`. `r11` was `0x246` and is now `0x2a6800`. `rip` was `0x7ff7fd8514da` and is now `0x7ff7fd8514df`. The instruction is 5 bytes long (`e8 05 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 60, line 92: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514df <main.main_Column+15>:    jmp    0x7ff7fd85147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7fd85147f     <main.main_Next>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7118c0           7411904                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x2a6800           2779136                ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7fd8514df` and is now `0x7ff7fd85147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 60, line 68: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff7fd85147f <main.main_Next>:    call   0x7ff7fd8537a5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7fd851484     <main.main_Next+5>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7118c0           7411904              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2a6800           2779136                ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff7fd85147f` and is now `0x7ff7fd851484`. The instruction is 5 bytes long (`e8 21 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 60, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7fd851484 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7fd851486     <main.main_Next+7>
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7118c0           7411904                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2a6800           2779136                ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7fd851484` and is now `0x7ff7fd851486`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 60, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7fd851486 <main.main_Next+7>:    je     0x7ff7fd8514e1 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7fd8514e1     <main.main_Close>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7118c0           7411904                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2a6800           2779136                ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7fd851486` and is now `0x7ff7fd8514e1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 60, line 94: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514e1 <main.main_Close>:    call   0x7ff7fd8537f2 <Close_Screen>
(gdb) nexti
[Thread 17432.0x4264 exited with code 0]
[Thread 17432.0x2c28 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514e6     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
* rdx 0x7ff7fd984aa3     140703088265891      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7118c0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff7fd984aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff7fd984aa3`. `r11` was `0x2a6800` and is now `0x246`. `rip` was `0x7ff7fd8514e1` and is now `0x7ff7fd8514e6`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 60, line 96: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514e6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514e8     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
  rdx 0x7ff7fd984aa3     140703088265891        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7fdbe3490    0x0000000000000001
0x5ffe60:    0x00007ffdff88ff39    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7fd8514e6` and is now `0x7ff7fd8514e8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 60, line 97: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514e8 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514ec     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
  rdx 0x7ff7fd984aa3     140703088265891        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7fdbe3490
0x5ffe88:    0x00007ff7fd8510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7fd968100    0x00000000005ffedc
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 56 = 6291064 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe78`. `rip` was `0x7ff7fd8514e8` and is now `0x7ff7fd8514ec`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 58 of 60, line 98: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ec <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514ee     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
  rdx 0x7ff7fd984aa3     140703088265891        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7fdbe3490    0x00007ff7fd8510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7fd968100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xc7` and is now `0x1`. `rip` was `0x7ff7fd8514ec` and is now `0x7ff7fd8514ee`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 60, line 99: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ee <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8514ef     <main.main_Pop_Regi…
* rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
  rdx 0x7ff7fd984aa3     140703088265891        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7fd8510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7fd968100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7fdbe3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x280` and is now `0x7ff7fdbe3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7fd8514ee` and is now `0x7ff7fd8514ef`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 be fd f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 60, line 100: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7fd8514ef <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7fd8510c9     <__tmainCRTStartup+…
  rbx 0x7ff7fdbe3490     140703090750608        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7fd984aa3     140703088265891        cs     0x33               51
  rdx 0x7ff7fd984aa3     140703088265891        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff7fdbe3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7fd968100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/40xb 0x7ff7fd96b000
0x7ff7fd96b000 <__data_start__>:    0x53    0x63    0x6f    0x70    0x65    0x00    0x2e    0x2e
0x7ff7fd96b008 <File_Base+2>:    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66    0x72
0x7ff7fd96b010 <File_Base+10>:    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32    0x2e
0x7ff7fd96b018 <File_Base+18>:    0x77    0x61    0x64    0x00    0x90    0x90    0x90    0x90
0x7ff7fd96b020 <My_Sound>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7fd8510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7fd8514ef` and is now `0x7ff7fd8510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 85 fd f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; The whole game, with sound. Name a WAD to play your own map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DisableCursor                                            ; hides the mouse pointer
extern Draw_Level_Now                                           ; draws the whole level
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Song                                                ; opens the music and starts it
extern Load_Sounds                                              ; loads all sounds
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level
extern Step_Sounds                                              ; plays what was asked for

global main                                                     ; let the linker see main

KEY_ENTER                     equ 257                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
File_Song:
  db        "../wads/music.mp3", 0                              ; your own music, if you like
Text_Fault:
  db        "A WAD file or the map is missing.", 10, 0          ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a map from Ultimate Doom Builder.
;
; @details There is no word about any level in the whole engine.
;
; @param   ecx  number of words in the command
; @param   rdx  address of their addresses
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  lea       rcx, [Title]                                        ; load the title
  call      Open_Screen                                         ; open the window
  call      DisableCursor                                       ; the mouse turns the player
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  mov       ebx, eax                                            ; keep if it worked
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  and       ebx, eax                                            ; both must work
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; the map
  and       ebx, eax                                            ; all three must work
  jz        .main_Fault                                         ; branch if one didn't
  call      Load_Colors                                         ; load the colors
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  call      Load_Sounds                                         ; load the sounds
  lea       rcx, [File_Song]                                    ; load the name of the file
  call      Load_Song                                           ; start the music
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Step_Sounds                                         ; then what is heard
  call      Draw_Level_Now                                      ; then one picture of it
  call      Show_Picture                                        ; show it
  mov       ecx, KEY_ENTER                                      ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Next                                          ; next picture
  mov       eax, [Health]                                       ; load the health
  test      eax, eax                                            ; is the player dead?
  jz        .main_Again                                         ; branch if so
  cmp       dword [Level_Done], 0                               ; or is the level finished?
  je        .main_Next                                          ; if not, just go on
.main_Again:
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin it again
  jmp       .main_Next                                          ; next picture
.main_Fault:
  lea       rcx, [Text_Fault]                                   ; load the text
  call      printf                                              ; say what is wrong
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                        | **What it does**                                             |
| -------- | ----------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DisableCursor`                          | `DisableCursor` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Level_Now`                         | `Draw_Level_Now` is not in this file. The linker finds it in another file. |
| 20       | `extern Health`                                 | `Health` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyPressed`                           | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 22       | `extern Level_Done`                             | `Level_Done` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`                            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Light`                             | `Load_Light` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Screen`                            | `Load_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Song`                              | `Load_Song` is not in this file. The linker finds it in another file. |
| 27       | `extern Load_Sounds`                            | `Load_Sounds` is not in this file. The linker finds it in another file. |
| 28       | `extern Load_Weapons`                           | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 29       | `extern Next_Picture`                           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 30       | `extern Open_Screen`                            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 31       | `extern printf`                                 | `printf` is not in this file. The linker finds it in a library. |
| 32       | `extern Show_Picture`                           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 33       | `extern Start_Level`                            | `Start_Level` is not in this file. The linker finds it in another file. |
| 34       | `extern Step_Level`                             | `Step_Level` is not in this file. The linker finds it in another file. |
| 35       | `extern Step_Sounds`                            | `Step_Sounds` is not in this file. The linker finds it in another file. |
| 37       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 39       | `KEY_ENTER equ 257`                             | It gives a number a name: `KEY_ENTER` means `257` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 45       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 46       | `Title:`                                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 47       | `db "My engine", 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 48       | `File_Base:`                                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 49       | `db "../wads/freedoom2.wad", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 50       | `File_Pictures:`                                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 51       | `db "../wads/otex.wad", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Map:`                                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 53       | `db "../wads/book.wad", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `Name_Of_Map:`                                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 55       | `db "MAP01", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `File_Song:`                                    | A name for the memory that follows. In the code, `File_Song` is the address of its first byte, and `[File_Song]` is what lies there. |
| 57       | `db "../wads/music.mp3", 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 58       | `Text_Fault:`                                   | A name for the memory that follows. In the code, `Text_Fault` is the address of its first byte, and `[Text_Fault]` is what lies there. |
| 59       | `db "A WAD file or the map is missing.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 65       | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 76       | `main:`                                         | The function `main` begins here. What it does: Plays a map from Ultimate Doom Builder. |
| 77       | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 78       | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 81       | `lea r12, [File_Map]`                           | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `cmp ecx, 2`                                    | It compares the number in `ecx` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 83       | `jb .main_Open`                                 | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 84       | `mov r12, [rdx+8]`                              | It goes to the memory at the address in `rdx` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 85       | `.main_Open:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 86       | `lea rcx, [Title]`                              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Open_Screen`                              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 88       | `call DisableCursor`                            | It calls the function `DisableCursor`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DisableCursor`. When `DisableCursor` is done, its `ret` comes back to the next line. What `DisableCursor` does: hides the mouse pointer. |
| 89       | `lea rcx, [File_Base]`                          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 91       | `mov ebx, eax`                                  | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 92       | `lea rcx, [File_Pictures]`                      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 94       | `and ebx, eax`                                  | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 95       | `mov rcx, r12`                                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 96       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 97       | `and ebx, eax`                                  | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 98       | `jz .main_Fault`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 99       | `call Load_Colors`                              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 100      | `call Load_Light`                               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 101      | `call Load_Weapons`                             | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 102      | `call Load_Screen`                              | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 103      | `call Load_Sounds`                              | It calls the function `Load_Sounds`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Sounds`. When `Load_Sounds` is done, its `ret` comes back to the next line. What `Load_Sounds` does: Loads all sounds. |
| 104      | `lea rcx, [File_Song]`                          | It works out the address of `File_Song` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 105      | `call Load_Song`                                | It calls the function `Load_Song`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Song`. When `Load_Song` is done, its `ret` comes back to the next line. What `Load_Song` does: Opens the music and starts it. |
| 106      | `lea rcx, [Name_Of_Map]`                        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `call Start_Level`                              | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 108      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 109      | `jz .main_Fault`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 110      | `.main_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 111      | `call Next_Picture`                             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 112      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 113      | `jz .main_Close`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 114      | `call Step_Level`                               | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 115      | `call Step_Sounds`                              | It calls the function `Step_Sounds`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Sounds`. When `Step_Sounds` is done, its `ret` comes back to the next line. What `Step_Sounds` does: Plays what was asked for. |
| 116      | `call Draw_Level_Now`                           | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 117      | `call Show_Picture`                             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 118      | `mov ecx, KEY_ENTER`                            | It puts the number `KEY_ENTER` (that is 257) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 119      | `call IsKeyPressed`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 120      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 121      | `jz .main_Next`                                 | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 122      | `mov eax, [Health]`                             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 123      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 124      | `jz .main_Again`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Again`. If no, it simply goes on with the next line. |
| 125      | `cmp dword [Level_Done], 0`                     | It compares the number in memory at the place that is called `Level_Done` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 126      | `je .main_Next`                                 | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 127      | `.main_Again:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Again`. |
| 128      | `lea rcx, [Name_Of_Map]`                        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `call Start_Level`                              | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 130      | `jmp .main_Next`                                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 131      | `.main_Fault:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 132      | `lea rcx, [Text_Fault]`                         | It works out the address of `Text_Fault` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 133      | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 134      | `.main_Close:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 135      | `call Close_Screen`                             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 136      | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 137      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 138      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 139      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 140      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 141      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK096
PS> ..\engine\build.ps1 game
Built: game.exe
PS> gdb -q .\game.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6fb7b1450 in main ()
(gdb) x/i $rip
=> 0x7ff6fb7b1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 96 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 65, line 78: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b1451     <main+1>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6fb8c8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6fbb43490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6fb7b1450` and is now `0x7ff6fb7b1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 b4 fb f6 7f 00 00`. As a number that is `0x7ff6fbb43490`.

#### Step 2 of 65, line 79: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b1453     <main+3>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6fbb43490
0x5ffe88:    0x00007ff6fb7b10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6fb8c8140    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6fb7b1451` and is now `0x7ff6fb7b1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 65, line 80: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b1457     <main+7>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6fb7b1453` and is now `0x7ff6fb7b1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 65, line 81: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1457 <main+7>:    lea    r12,[rip+0x119bd3]        # 0x7ff6fb8cb031 <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b145e     <main+14>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb031` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff6fb8cb031`. `rip` was `0x7ff6fb7b1457` and is now `0x7ff6fb7b145e`. The instruction is 7 bytes long (`4c 8d 25 d3 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 65, line 82: `cmp ecx, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b145e <main+14>:    cmp    ecx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b1461     <main+17>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6fb7b145e` and is now `0x7ff6fb7b1461`. The instruction is 3 bytes long (`83 f9 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 65, line 83: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1461 <main+17>:    jb     0x7ff6fb7b1467 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b1467     <main.main_Open>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6fb7b1461` and is now `0x7ff6fb7b1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 65, line 86: `lea rcx, [Title]`

*load the title*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1467 <main.main_Open>:    lea    rcx,[rip+0x119b92]        # 0x7ff6fb8cb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x68f8f0           6879472              * rip    0x7ff6fb7b146e     <main.main_Open+7>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x689e58           6856280                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6fb8cb000     140698758983680        r10 0x53af45dc39dc     92012256442844         cs     0x33               51
  rdx 0x688d00           6851840                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6fb8cb000`. `rip` was `0x7ff6fb7b1467` and is now `0x7ff6fb7b146e`. The instruction is 7 bytes long (`48 8d 0d 92 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 65, line 87: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b146e <main.main_Open+7>:    call   0x7ff6fb7b37d0 <Open_Screen>
(gdb) nexti
[New Thread 9084.0x338c]
[New Thread 9084.0x2e1c]
[New Thread 9084.0x5a9c]
[New Thread 9084.0x7e8]
[Thread 9084.0x7e8 exited with code 0]
[New Thread 9084.0x6064]
[New Thread 9084.0x594c]
[New Thread 9084.0x37dc]
[New Thread 9084.0x3c9c]
[Thread 9084.0x3c9c exited with code 0]
[Thread 9084.0x6064 exited with code 1]
[New Thread 9084.0x5d14]
[New Thread 9084.0x2c30]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6fb7b1473     <main.main_Open+12>
  rbx 0x7ff6fbb43490     140698761573520      * r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6fbb435d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6fb8cb000` and is now `0x3c`. `rdx` was `0x688d00` and is now `0x71c18690`. `r8` was `0x68f8f0` and is now `0xe3830d20`. `r9` was `0x689e58` and is now `0xbeeb8da01859f727`. `r10` was `0x53af45dc39dc` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6fb7b146e` and is now `0x7ff6fb7b1473`. The instruction is 5 bytes long (`e8 5d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 65, line 88: `call DisableCursor`

*the mouse turns the player*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1473 <main.main_Open+12>:    call   0x7ff6fb7b167f <DisableCursor>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6fb7b1478     <main.main_Open+17>
  rbx 0x7ff6fbb43490     140698761573520        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `DisableCursor`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6fb7b1473` and is now `0x7ff6fb7b1478`. The instruction is 5 bytes long (`e8 07 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 65, line 89: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1478 <main.main_Open+17>:    lea    rcx,[rip+0x119b8b]        # 0x7ff6fb8cb00a <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6fb7b147f     <main.main_Open+24>
  rbx 0x7ff6fbb43490     140698761573520        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff6fb8cb00a     140698758983690        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb00a` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6fb8cb00a`. `rip` was `0x7ff6fb7b1478` and is now `0x7ff6fb7b147f`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 65, line 90: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b147f <main.main_Open+24>:    call   0x7ff6fb7b4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1484     <main.main_Open+29>
  rbx 0x7ff6fbb43490     140698761573520      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xce3c461          216253537            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff6fb8cb00a` and is now `0xce3c461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6fb7b147f` and is now `0x7ff6fb7b1484`. The instruction is 5 bytes long (`e8 08 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 65, line 91: `mov ebx, eax`

*keep if it worked*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1484 <main.main_Open+29>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1486     <main.main_Open+31>
* rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xce3c461          216253537              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0xfbb43490`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6fbb43490` and is now `0x1`. `rip` was `0x7ff6fb7b1484` and is now `0x7ff6fb7b1486`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 65, line 92: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1486 <main.main_Open+31>:    lea    rcx,[rip+0x119b93]        # 0x7ff6fb8cb020 <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b148d     <main.main_Open+38>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6fb8cb020     140698758983712        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb020` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xce3c461` and is now `0x7ff6fb8cb020`. `rip` was `0x7ff6fb7b1486` and is now `0x7ff6fb7b148d`. The instruction is 7 bytes long (`48 8d 0d 93 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 65, line 93: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b148d <main.main_Open+38>:    call   0x7ff6fb7b4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1492     <main.main_Open+43>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11287914         287865108              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6fb8cb020` and is now `0x11287914`. `rip` was `0x7ff6fb7b148d` and is now `0x7ff6fb7b1492`. The instruction is 5 bytes long (`e8 fa 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 65, line 94: `and ebx, eax`

*both must work*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1492 <main.main_Open+43>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1494     <main.main_Open+45>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x11287914         287865108              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff6fb7b1492` and is now `0x7ff6fb7b1494`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 65, line 95: `mov rcx, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1494 <main.main_Open+45>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1497     <main.main_Open+48>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6fb8cb031     140698758983729        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is `0x7ff6fb8cb031`. Before, `rcx` held `0x11287914`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x11287914` and is now `0x7ff6fb8cb031`. `rip` was `0x7ff6fb7b1494` and is now `0x7ff6fb7b1497`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 65, line 96: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1497 <main.main_Open+48>:    call   0x7ff6fb7b4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b149c     <main.main_Open+53>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x982af28          159559464            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6fb8cb031` and is now `0x982af28`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff6fb7b1497` and is now `0x7ff6fb7b149c`. The instruction is 5 bytes long (`e8 f0 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 65, line 97: `and ebx, eax`

*all three must work*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b149c <main.main_Open+53>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b149e     <main.main_Open+55>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x982af28          159559464              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff6fb7b149c` and is now `0x7ff6fb7b149e`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 65, line 98: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b149e <main.main_Open+55>:    je     0x7ff6fb7b1525 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14a4     <main.main_Open+61>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x982af28          159559464              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b149e` and is now `0x7ff6fb7b14a4`. The instruction is 6 bytes long (`0f 84 81 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 65, line 99: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14a4 <main.main_Open+61>:    call   0x7ff6fb7b3050 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14a9     <main.main_Open+66>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xbb6c16c          196526444              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6fb9c0bdc     140698759990236        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x982af28` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xbb6c16c`. `r11` was `0x0` and is now `0x7ff6fb9c0bdc`. `rip` was `0x7ff6fb7b14a4` and is now `0x7ff6fb7b14a9`. The instruction is 5 bytes long (`e8 a7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 65, line 100: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14a9 <main.main_Open+66>:    call   0x7ff6fb7b2ce0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff6fb7b14ae     <main.main_Open+71>
  rbx 0x1                1                    * r9  0x5ffd70           6290800                eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x0`. `rdx` was `0x10000` and is now `0xffffffff`. `r8` was `0x7ffffffffffffffc` and is now `0x1`. `r9` was `0x0` and is now `0x5ffd70`. `r10` was `0xbb6c16c` and is now `0xfefefefefefefeff`. `r11` was `0x7ff6fb9c0bdc` and is now `0x8080808080808080`. `rip` was `0x7ff6fb7b14a9` and is now `0x7ff6fb7b14ae`. The instruction is 5 bytes long (`e8 32 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 65, line 101: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14ae <main.main_Open+71>:    call   0x7ff6fb7b51db <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r8  0xc                12                   * rip    0x7ff6fb7b14b3     <main.main_Open+76>
  rbx 0x1                1                    * r9  0x6c               108                    eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7                7                      cs     0x33               51
* rdx 0x7ff6fb8e3d50     140698759085392      * r11 0x7ff6fbb366f8     140698761520888        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x0` and is now `0x3`. `rdx` was `0xffffffff` and is now `0x7ff6fb8e3d50`. `r8` was `0x1` and is now `0xc`. `r9` was `0x5ffd70` and is now `0x6c`. `r10` was `0xfefefefefefefeff` and is now `0x7`. `r11` was `0x8080808080808080` and is now `0x7ff6fbb366f8`. `rip` was `0x7ff6fb7b14ae` and is now `0x7ff6fb7b14b3`. The instruction is 5 bytes long (`e8 28 3d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 65, line 102: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14b3 <main.main_Open+76>:    call   0x7ff6fb7b26a0 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                   * r8  0x55               85                   * rip    0x7ff6fb7b14b8     <main.main_Open+81>
  rbx 0x1                1                    * r9  0x7                7                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                    * r10 0x7ff6fb9c0abc     140698759989948        cs     0x33               51
  rdx 0x7ff6fb8e3d50     140698759085392      * r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `r8` was `0xc` and is now `0x55`. `r9` was `0x6c` and is now `0x7`. `r10` was `0x7` and is now `0x7ff6fb9c0abc`. `r11` was `0x7ff6fbb366f8` and is now `0x5ffc20`. `rip` was `0x7ff6fb7b14b3` and is now `0x7ff6fb7b14b8`. The instruction is 5 bytes long (`e8 e8 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 65, line 103: `call Load_Sounds`

*load the sounds*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14b8 <main.main_Open+81>:    call   0x7ff6fb7b3c6e <Load_Sounds>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x55               85                   * rip    0x7ff6fb7b14bd     <main.main_Open+86>
  rbx 0x1                1                      r9  0x7                7                    * eflags 0x202              [ IF ]
* rcx 0x7ff6fbac91b0     140698761073072      * r10 0xbc52928          197470504              cs     0x33               51
* rdx 0x7ff6fbac91d8     140698761073112      * r11 0x25a3             9635                   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Sounds`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x1`. `rcx` was `0x3` and is now `0x7ff6fbac91b0`. `rdx` was `0x7ff6fb8e3d50` and is now `0x7ff6fbac91d8`. `r10` was `0x7ff6fb9c0abc` and is now `0xbc52928`. `r11` was `0x5ffc20` and is now `0x25a3`. `rip` was `0x7ff6fb7b14b8` and is now `0x7ff6fb7b14bd`. The instruction is 5 bytes long (`e8 b1 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 65, line 104: `lea rcx, [File_Song]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14bd <main.main_Open+86>:    lea    rcx,[rip+0x119b84]        # 0x7ff6fb8cb048 <File_Song>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x55               85                   * rip    0x7ff6fb7b14c4     <main.main_Open+93>
  rbx 0x1                1                      r9  0x7                7                      eflags 0x202              [ IF ]
* rcx 0x7ff6fb8cb048     140698758983752        r10 0xbc52928          197470504              cs     0x33               51
  rdx 0x7ff6fbac91d8     140698761073112        r11 0x25a3             9635                   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb048` goes into `rcx`. This is the address of `File_Song`.
- **Registers:**  `rcx` was `0x7ff6fbac91b0` and is now `0x7ff6fb8cb048`. `rip` was `0x7ff6fb7b14bd` and is now `0x7ff6fb7b14c4`. The instruction is 7 bytes long (`48 8d 0d 84 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 65, line 105: `call Load_Song`

*start the music*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14c4 <main.main_Open+93>:    call   0x7ff6fb7b3cfc <Load_Song>
(gdb) nexti
(gdb) info registers
* rax 0xffffff00         4294967040           * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14c9     <main.main_Open+98>
  rbx 0x1                1                    * r9  0xab08640          179340864              eflags 0x202              [ IF ]
* rcx 0x680000           6815744              * r10 0x680000           6815744                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffbd0           6290384                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Load_Song`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xffffff00`. `rcx` was `0x7ff6fb8cb048` and is now `0x680000`. `rdx` was `0x7ff6fbac91d8` and is now `0x10000`. `r8` was `0x55` and is now `0x7ffffffffffffffc`. `r9` was `0x7` and is now `0xab08640`. `r10` was `0xbc52928` and is now `0x680000`. `r11` was `0x25a3` and is now `0x5ffbd0`. `rip` was `0x7ff6fb7b14c4` and is now `0x7ff6fb7b14c9`. The instruction is 5 bytes long (`e8 33 28 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 65, line 106: `lea rcx, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14c9 <main.main_Open+98>:    lea    rcx,[rip+0x119b72]        # 0x7ff6fb8cb042 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0xffffff00         4294967040             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14d0     <main.main_Open+105>
  rbx 0x1                1                      r9  0xab08640          179340864              eflags 0x202              [ IF ]
* rcx 0x7ff6fb8cb042     140698758983746        r10 0x680000           6815744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbd0           6290384                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb042` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x680000` and is now `0x7ff6fb8cb042`. `rip` was `0x7ff6fb7b14c9` and is now `0x7ff6fb7b14d0`. The instruction is 7 bytes long (`48 8d 0d 72 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 65, line 107: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14d0 <main.main_Open+105>:    call   0x7ff6fb7b2c73 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0xffffffff         4294967295           * rip    0x7ff6fb7b14d5     <main.main_Open+110>
  rbx 0x1                1                    * r9  0xee               238                    eflags 0x202              [ IF ]
* rcx 0x982a336          159556406            * r10 0xac8ecb0          180939952              cs     0x33               51
* rdx 0x2                2                    * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffffff00` and is now `0x1`. `rcx` was `0x7ff6fb8cb042` and is now `0x982a336`. `rdx` was `0x10000` and is now `0x2`. `r8` was `0x7ffffffffffffffc` and is now `0xffffffff`. `r9` was `0xab08640` and is now `0xee`. `r10` was `0x680000` and is now `0xac8ecb0`. `r11` was `0x5ffbd0` and is now `0x15`. `rip` was `0x7ff6fb7b14d0` and is now `0x7ff6fb7b14d5`. The instruction is 5 bytes long (`e8 9e 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 65, line 108: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14d5 <main.main_Open+110>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff6fb7b14d7     <main.main_Open+112>
  rbx 0x1                1                      r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0x982a336          159556406              r10 0xac8ecb0          180939952              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6fb7b14d5` and is now `0x7ff6fb7b14d7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 65, line 109: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14d7 <main.main_Open+112>:    je     0x7ff6fb7b1525 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff6fb7b14d9     <main.main_Next>
  rbx 0x1                1                      r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0x982a336          159556406              r10 0xac8ecb0          180939952              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b14d7` and is now `0x7ff6fb7b14d9`. The instruction is 2 bytes long (`74 4c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 65, line 111: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14d9 <main.main_Next>:    call   0x7ff6fb7b37f5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14de     <main.main_Next+5>
  rbx 0x1                1                    * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x982a336` and is now `0x5ffdc0`. `rdx` was `0x2` and is now `0x0`. `r8` was `0xffffffff` and is now `0x7ffffffffffffffc`. `r9` was `0xee` and is now `0x10000`. `r10` was `0xac8ecb0` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff6fb7b14d9` and is now `0x7ff6fb7b14de`. The instruction is 5 bytes long (`e8 17 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 65, line 112: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14de <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14e0     <main.main_Next+7>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6fb7b14de` and is now `0x7ff6fb7b14e0`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 65, line 113: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14e0 <main.main_Next+7>:    je     0x7ff6fb7b1531 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14e2     <main.main_Next+9>
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b14e0` and is now `0x7ff6fb7b14e2`. The instruction is 2 bytes long (`74 4f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 65, line 114: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14e2 <main.main_Next+9>:    call   0x7ff6fb7b2be1 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14e7     <main.main_Next+14>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac8fa90          180943504              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff6fbb3673c     140698761520956      * r11 0xac8d7e0          180934624              ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac8fa90`. `rdx` was `0x0` and is now `0x7ff6fbb3673c`. `r11` was `0x246` and is now `0xac8d7e0`. `rip` was `0x7ff6fb7b14e2` and is now `0x7ff6fb7b14e7`. The instruction is 5 bytes long (`e8 fa 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 65, line 115: `call Step_Sounds`

*then what is heard*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14e7 <main.main_Next+14>:    call   0x7ff6fb7b3d48 <Step_Sounds>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b14ec     <main.main_Next+19>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0xac8fa90          180943504              r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6fbb3673c     140698761520956        r11 0xac8d7e0          180934624              ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Step_Sounds`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6fb7b14e7` and is now `0x7ff6fb7b14ec`. The instruction is 5 bytes long (`e8 5c 28 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 65, line 116: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14ec <main.main_Next+19>:    call   0x7ff6fb7b2c2f <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6fbb3b048     140698761539656      * r8  0x9687830          157841456            * rip    0x7ff6fb7b14f1     <main.main_Next+24>
  rbx 0x1                1                    * r9  0x9687830          157841456            * eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x9738fd0          158568400              cs     0x33               51
* rdx 0x7ff6fbb3b048     140698761539656      * r11 0x7ff6fbb366f8     140698761520888        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff6fbb3b048`. `rcx` was `0xac8fa90` and is now `0xff`. `rdx` was `0x7ff6fbb3673c` and is now `0x7ff6fbb3b048`. `r8` was `0x7ffffffffffffffc` and is now `0x9687830`. `r9` was `0x10000` and is now `0x9687830`. `r10` was `0x0` and is now `0x9738fd0`. `r11` was `0xac8d7e0` and is now `0x7ff6fbb366f8`. `rip` was `0x7ff6fb7b14ec` and is now `0x7ff6fb7b14f1`. The instruction is 5 bytes long (`e8 3e 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 65, line 117: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14f1 <main.main_Next+24>:    call   0x7ff6fb7b3834 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6fb7b14f6     <main.main_Next+29>
  rbx 0x1                1                    * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6be000           7069696              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x227800           2258944                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6fbb3b048` and is now `0x1`. `rcx` was `0xff` and is now `0x6be000`. `rdx` was `0x7ff6fbb3b048` and is now `0x0`. `r8` was `0x9687830` and is now `0x0`. `r9` was `0x9687830` and is now `0x0`. `r10` was `0x9738fd0` and is now `0x7ffd1197a720`. `r11` was `0x7ff6fbb366f8` and is now `0x227800`. `rip` was `0x7ff6fb7b14f1` and is now `0x7ff6fb7b14f6`. The instruction is 5 bytes long (`e8 3e 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 65, line 118: `mov ecx, KEY_ENTER`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14f6 <main.main_Next+29>:    mov    ecx,0x101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6fb7b14fb     <main.main_Next+34>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x101              257                    r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x227800           2258944                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It puts the number 257 (in hex `0x101`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x6be000`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x6be000` and is now `0x101`. `rip` was `0x7ff6fb7b14f6` and is now `0x7ff6fb7b14fb`. The instruction is 5 bytes long (`b9 01 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 65, line 119: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14fb <main.main_Next+34>:    call   0x7ff6fb7b1634 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b1500     <main.main_Next+39>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                  * r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x7ff6fb8cb0a4`. `r11` was `0x227800` and is now `0x2`. `rip` was `0x7ff6fb7b14fb` and is now `0x7ff6fb7b1500`. The instruction is 5 bytes long (`e8 34 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 65, line 120: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1500 <main.main_Next+39>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b1502     <main.main_Next+41>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6fb7b1500` and is now `0x7ff6fb7b1502`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 65, line 121: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1502 <main.main_Next+41>:    je     0x7ff6fb7b14d9 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b14d9     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6fb7b1502` and is now `0x7ff6fb7b14d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 65, line 111: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14d9 <main.main_Next>:    call   0x7ff6fb7b37f5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b14de     <main.main_Next+5>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x101              257                  * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x7ff6fb8cb0a4` and is now `0x2`. `rip` was `0x7ff6fb7b14d9` and is now `0x7ff6fb7b14de`. The instruction is 5 bytes long (`e8 17 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 65, line 112: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14de <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b14e0     <main.main_Next+7>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6fb7b14de` and is now `0x7ff6fb7b14e0`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 65, line 113: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b14e0 <main.main_Next+7>:    je     0x7ff6fb7b1531 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b1531     <main.main_Close>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6fb7b14e0` and is now `0x7ff6fb7b1531`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 65, line 135: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1531 <main.main_Close>:    call   0x7ff6fb7b3842 <Close_Screen>
(gdb) nexti
[Thread 9084.0x2c30 exited with code 0]
[Thread 9084.0x5d14 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1536     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
* rdx 0x7ff6fb8e4aa3     140698759088803      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x101` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6fb8e4aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff6fb8e4aa3`. `r11` was `0x2` and is now `0x246`. `rip` was `0x7ff6fb7b1531` and is now `0x7ff6fb7b1536`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 65, line 137: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1536 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1538     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
  rdx 0x7ff6fb8e4aa3     140698759088803        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6fb7b1536` and is now `0x7ff6fb7b1538`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 65, line 138: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1538 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b153c     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
  rdx 0x7ff6fb8e4aa3     140698759088803        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6fbb43490
0x5ffe88:    0x00007ff6fb7b10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6fb8c8140    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff6fb7b1538` and is now `0x7ff6fb7b153c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 65, line 139: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b153c <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b153e     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
  rdx 0x7ff6fb8e4aa3     140698759088803        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6fb8c8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x7ff6fb8cb031` and is now `0x1`. `rip` was `0x7ff6fb7b153c` and is now `0x7ff6fb7b153e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 65, line 140: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b153e <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b153f     <main.main_Pop_Regi…
* rbx 0x7ff6fbb43490     140698761573520        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
  rdx 0x7ff6fb8e4aa3     140698759088803        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6fb7b10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6fb8c8140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6fbb43490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff6fbb43490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6fb7b153e` and is now `0x7ff6fb7b153f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 b4 fb f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 65, line 141: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b153f <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b10c9     <__tmainCRTStartup+…
  rbx 0x7ff6fbb43490     140698761573520        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6fb8e4aa3     140698759088803        cs     0x33               51
  rdx 0x7ff6fb8e4aa3     140698759088803        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x688d00           6851840                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x688890           6850704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6fb8c8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6fb7b10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6fb7b153f` and is now `0x7ff6fb7b10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 7b fb f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `CF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x1` is the place of `CF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags &= ~0x1
```

#### Step 51 of 65, line 83: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1461 <main+17>:    jb     0x7ff6fb7b1467 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x7df9b0           8255920              * rip    0x7ff6fb7b1463     <main+19>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x7d9e58           8232536                eflags 0x296              [ PF AF SF IF ]
  rcx 0x1                1                      r10 0x4f5f0d95d458     87269668410456         cs     0x33               51
  rdx 0x7d8d00           8228096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8d00           8228096                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d8890           8226960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b1461` and is now `0x7ff6fb7b1463`. The instruction is 2 bytes long (`72 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 65, line 84: `mov r12, [rdx+8]`

*load its name*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1463 <main+19>:    mov    r12,QWORD PTR [rdx+0x8]
(gdb) x/8xb 0x7d8d08
0x7d8d08:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6fbb435d0     140698761573840        r8  0x7df9b0           8255920              * rip    0x7ff6fb7b1467     <main.main_Open>
  rbx 0x7ff6fbb43490     140698761573520        r9  0x7d9e58           8232536                eflags 0x296              [ PF AF SF IF ]
  rcx 0x1                1                      r10 0x4f5f0d95d458     87269668410456         cs     0x33               51
  rdx 0x7d8d00           8228096                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8d00           8228096                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d8890           8226960                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
(gdb) x/8xb 0x7d8d08
0x7d8d08:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdx` holds 8228096 (in hex `0x7d8d00`). It calculates `rdx+0x8` and gets `0x7d8d08`. It copies 8 bytes from the memory at `[rdx+8]` into `r12`. The number is `0`. Before, `r12` held `0x7ff6fb8cb031`. That old number is gone now. The memory at `[rdx+8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7ff6fb8cb031` and is now `0x0`. `rip` was `0x7ff6fb7b1463` and is now `0x7ff6fb7b1467`. The instruction is 4 bytes long (`4c 8b 62 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7d8d08`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+78
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 53 of 65, line 98: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b149e <main.main_Open+55>:    je     0x7ff6fb7b1525 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1525     <main.main_Fault>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
  rcx 0x97c86d8          159155928              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x668d00           6720768                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668890           6719632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fault`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6fb7b149e` and is now `0x7ff6fb7b1525`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 65, line 132: `lea rcx, [Text_Fault]`

*load the text*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1525 <main.main_Fault>:    lea    rcx,[rip+0x119b2e]        # 0x7ff6fb8cb05a <Text_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b152c     <main.main_Fault+7>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
* rcx 0x7ff6fb8cb05a     140698758983770        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x668d00           6720768                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668890           6719632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb05a` goes into `rcx`. This is the address of `Text_Fault`.
- **Registers:**  `rcx` was `0x97c86d8` and is now `0x7ff6fb8cb05a`. `rip` was `0x7ff6fb7b1525` and is now `0x7ff6fb7b152c`. The instruction is 7 bytes long (`48 8d 0d 2e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 65, line 133: `call printf`

*say what is wrong*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b152c <main.main_Fault+7>:    call   0x7ff6fb8c9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6fb7b1531     <main.main_Close>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x668d00           6720768                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668890           6719632                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x22`. `rcx` was `0x7ff6fb8cb05a` and is now `0x5ffda0`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x5ffca0`. `rip` was `0x7ff6fb7b152c` and is now `0x7ff6fb7b1531`. The instruction is 5 bytes long (`e8 df 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+178
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 56 of 65, line 121: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1502 <main.main_Next+41>:    je     0x7ff6fb7b14d9 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6fb7b1504     <main.main_Next+43>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b1502` and is now `0x7ff6fb7b1504`. The instruction is 2 bytes long (`74 d5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 65, line 122: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1504 <main.main_Next+43>:    mov    eax,DWORD PTR [rip+0x11cb56]        # 0x7ff6fb8ce060 <Health>
(gdb) x/4xb 0x7ff6fb8ce060
0x7ff6fb8ce060 <Health>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b150a     <main.main_Next+49>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
(gdb) x/4xb 0x7ff6fb8ce060
0x7ff6fb8ce060 <Health>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6fb8ce060`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x7ff6fb7b1504` and is now `0x7ff6fb7b150a`. The instruction is 6 bytes long (`8b 05 56 cb 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6fb8ce060`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 58 of 65, line 123: `test eax, eax`

*is the player dead?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b150a <main.main_Next+49>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b150c     <main.main_Next+51>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `test` looks at `eax`, which holds 100 (in hex `0x64`). It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6fb7b150a` and is now `0x7ff6fb7b150c`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 65, line 124: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b150c <main.main_Next+51>:    je     0x7ff6fb7b1517 <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b150e     <main.main_Next+53>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6fb7b150c` and is now `0x7ff6fb7b150e`. The instruction is 2 bytes long (`74 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 65, line 125: `cmp dword [Level_Done], 0`

*or is the level finished?*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b150e <main.main_Next+53>:    cmp    DWORD PTR [rip+0x16f523],0x0        # 0x7ff6fb920a38 <Level_Done>
(gdb) x/4xb 0x7ff6fb920a38
0x7ff6fb920a38 <Level_Done>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b1515     <main.main_Next+60>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
(gdb) x/4xb 0x7ff6fb920a38
0x7ff6fb920a38 <Level_Done>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6fb920a38`. `cmp` compares the memory at `[Level_Done]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6fb7b150e` and is now `0x7ff6fb7b1515`. The instruction is 7 bytes long (`83 3d 23 f5 16 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6fb920a38`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 61 of 65, line 126: `je .main_Next`

*if not, just go on*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1515 <main.main_Next+60>:    je     0x7ff6fb7b14d9 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b14d9     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x788d00           7900416                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788890           7899280                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6fb7b1515` and is now `0x7ff6fb7b14d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+178
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+188
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 62 of 65, line 124: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b150c <main.main_Next+51>:    je     0x7ff6fb7b1517 <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b1517     <main.main_Again>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
  rcx 0x101              257                    r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x698d00           6917376                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x698890           6916240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Again`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6fb7b150c` and is now `0x7ff6fb7b1517`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 65, line 128: `lea rcx, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1517 <main.main_Again>:    lea    rcx,[rip+0x119b24]        # 0x7ff6fb8cb042 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff6fb7b151e     <main.main_Again+7>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
* rcx 0x7ff6fb8cb042     140698758983746        r10 0x7ff6fb8cb0a4     140698758983844        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x698d00           6917376                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x698890           6916240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6fb8cb042` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x101` and is now `0x7ff6fb8cb042`. `rip` was `0x7ff6fb7b1517` and is now `0x7ff6fb7b151e`. The instruction is 7 bytes long (`48 8d 0d 24 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 65, line 129: `call Start_Level`

*begin it again*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b151e <main.main_Again+7>:    call   0x7ff6fb7b2c73 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9000             36864                * rip    0x7ff6fb7b1523     <main.main_Again+12>
  rbx 0x1                1                    * r9  0x7ff6fbac9238     140698761073208      * eflags 0x202              [ IF ]
* rcx 0x95b0dc6          156962246            * r10 0xab2cda0          179490208              cs     0x33               51
  rdx 0x0                0                    * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x698d00           6917376                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x698890           6916240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x1`. `rcx` was `0x7ff6fb8cb042` and is now `0x95b0dc6`. `r8` was `0x0` and is now `0x9000`. `r9` was `0x0` and is now `0x7ff6fbac9238`. `r10` was `0x7ff6fb8cb0a4` and is now `0xab2cda0`. `r11` was `0x2` and is now `0x15`. `rip` was `0x7ff6fb7b151e` and is now `0x7ff6fb7b1523`. The instruction is 5 bytes long (`e8 50 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 65, line 130: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6fb7b1523 <main.main_Again+12>:    jmp    0x7ff6fb7b14d9 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9000             36864                * rip    0x7ff6fb7b14d9     <main.main_Next>
  rbx 0x1                1                      r9  0x7ff6fbac9238     140698761073208        eflags 0x202              [ IF ]
  rcx 0x95b0dc6          156962246              r10 0xab2cda0          179490208              cs     0x33               51
  rdx 0x0                0                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff6fb8cb031     140698758983729        ds     0x2b               43
  rdi 0x2d               45                     r13 0x698d00           6917376                es     0x2b               43
  rbp 0x7ff6fbb43498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x698890           6916240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6fbb43490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6fbb43490    0x00007ff6fb7b10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6fb7b1523` and is now `0x7ff6fb7b14d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `list.asm`: the source code

```nasm
;
; FILE: list.asm
;
; DESCRIPTION:
; Solution: tells rate and length of all sounds of the game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern printf                                                   ; writes text on the screen
extern Read_Sound                                               ; reads the samples of a sound
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
Form:
  db        "%.8s  %5d per second  %6d samples", 10, 0          ; one line
  align     8                                                   ; begin at a multiple of 8
Names:
  dq        "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"      ; names
Names_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads four sounds without playing them.
;
; @details A name with eight letters has no 0 at the end, so %.8s.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rbx, [Names]                                        ; begin with the first name
.main_Next:
  mov       rcx, [rbx]                                          ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Skip                                          ; branch if not
  lea       rcx, [Form]                                         ; load address of the form
  mov       rdx, rbx                                            ; load address of the name
  mov       r8d, [Sound_Wave+4]                                 ; load the samples per second
  mov       r9d, [Sound_Wave]                                   ; load the number of samples
  call      printf                                              ; write the line
.main_Skip:
  add       rbx, 8                                              ; go to the next name
  lea       rax, [Names_End]                                    ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                            | **What it does**                                             |
| -------- | --------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                             | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                    | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                                     | `printf` is not in this file. The linker finds it in a library. |
| 18       | `extern Read_Sound`                                 | `Read_Sound` is not in this file. The linker finds it in another file. |
| 19       | `extern Sound_Wave`                                 | `Sound_Wave` is not in this file. The linker finds it in a library. |
| 21       | `global main`                                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 27       | `section .data`                                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `File_Base:`                                        | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 29       | `db "../wads/freedoom2.wad", 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Form:`                                             | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "%.8s %5d per second %6d samples", 10, 0`       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `align 8`                                           | It leaves bytes empty until the address is divisible by 8.   |
| 33       | `Names:`                                            | A name for the memory that follows. In the code, `Names` is the address of its first byte, and `[Names]` is what lies there. |
| 34       | `dq "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"` | It writes 4 groups of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 35       | `Names_End:`                                        | A name for the memory that follows. In the code, `Names_End` is the address of its first byte, and `[Names_End]` is what lies there. |
| 41       | `section .text`                                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 51       | `main:`                                             | The function `main` begins here. What it does: Reads four sounds without playing them. |
| 52       | `.main_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 53       | `push rbx`                                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 54       | `sub rsp, 32`                                       | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `lea rcx, [File_Base]`                              | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `call Add_Wad`                                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 57       | `lea rbx, [Names]`                                  | It works out the address of `Names` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `.main_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 59       | `mov rcx, [rbx]`                                    | It goes to the memory at the address in `rbx`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 60       | `call Read_Sound`                                   | It calls the function `Read_Sound`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Sound`. When `Read_Sound` is done, its `ret` comes back to the next line. What `Read_Sound` does: Reads the samples of a sound. |
| 61       | `test eax, eax`                                     | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 62       | `jz .main_Skip`                                     | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 63       | `lea rcx, [Form]`                                   | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov rdx, rbx`                                      | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 65       | `mov r8d, [Sound_Wave+4]`                           | It goes to the memory at the address of `Sound_Wave` plus 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 66       | `mov r9d, [Sound_Wave]`                             | It goes to the memory at the place that is called `Sound_Wave`, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 67       | `call printf`                                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Skip:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 69       | `add rbx, 8`                                        | It adds the number 8 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 70       | `lea rax, [Names_End]`                              | It works out the address of `Names_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `cmp rbx, rax`                                      | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 72       | `jb .main_Next`                                     | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 73       | `.main_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`                                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `add rsp, 32`                                       | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `pop rbx`                                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 77       | `ret`                                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `list` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK096
PS> ..\engine\build.ps1 list
Built: list.exe
PS> gdb -q .\list.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff65a641450 in main ()
(gdb) x/i $rip
=> 0x7ff65a641450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 96 list
```

#### Step 1 of 61, line 53: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff65a641450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a9d35d0     140696058934736        r8  0x75eab0           7727792              * rip    0x7ff65a641451     <main+1>
  rbx 0x7ff65a9d3490     140696058934416        r9  0x74f4b8           7664824                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x16c3a9209b53     25029611920211         cs     0x33               51
  rdx 0x74e360           7660384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff65a7580c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff65a9d3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff65a641450` and is now `0x7ff65a641451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 9d 5a f6 7f 00 00`. As a number that is `0x7ff65a9d3490`.

#### Step 2 of 61, line 54: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff65a641451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a9d35d0     140696058934736        r8  0x75eab0           7727792              * rip    0x7ff65a641455     <main+5>
  rbx 0x7ff65a9d3490     140696058934416        r9  0x74f4b8           7664824                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x16c3a9209b53     25029611920211         cs     0x33               51
  rdx 0x74e360           7660384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff65a641451` and is now `0x7ff65a641455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 61, line 55: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff65a641455 <main+5>:    lea    rcx,[rip+0x119ba4]        # 0x7ff65a75b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a9d35d0     140696058934736        r8  0x75eab0           7727792              * rip    0x7ff65a64145c     <main+12>
  rbx 0x7ff65a9d3490     140696058934416        r9  0x74f4b8           7664824                eflags 0x206              [ PF IF ]
* rcx 0x7ff65a75b000     140696056344576        r10 0x16c3a9209b53     25029611920211         cs     0x33               51
  rdx 0x74e360           7660384                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b000` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff65a75b000`. `rip` was `0x7ff65a641455` and is now `0x7ff65a64145c`. The instruction is 7 bytes long (`48 8d 0d a4 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 61, line 56: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff65a64145c <main+12>:    call   0x7ff65a6449dc <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641461     <main+17>
  rbx 0x7ff65a9d3490     140696058934416      * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x4290461          69796961             * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff65a9d35d0` and is now `0x1`. `rcx` was `0x7ff65a75b000` and is now `0x4290461`. `rdx` was `0x74e360` and is now `0x10000`. `r8` was `0x75eab0` and is now `0x7ffffffffffffffc`. `r9` was `0x74f4b8` and is now `0x0`. `r10` was `0x16c3a9209b53` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x0`. `rip` was `0x7ff65a64145c` and is now `0x7ff65a641461`. The instruction is 5 bytes long (`e8 7b 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 61, line 57: `lea rbx, [Names]`

*begin with the first name*

```text
(gdb) x/i $rip
=> 0x7ff65a641461 <main+17>:    lea    rbx,[rip+0x119bd8]        # 0x7ff65a75b040 <Names>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641468     <main.main_Next>
* rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4290461          69796961               r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b040` goes into `rbx`. This is the address of `Names`.
- **Registers:**  `rbx` was `0x7ff65a9d3490` and is now `0x7ff65a75b040`. `rip` was `0x7ff65a641461` and is now `0x7ff65a641468`. The instruction is 7 bytes long (`48 8d 1d d8 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 61, line 59: `mov rcx, [rbx]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff65a641468 <main.main_Next>:    mov    rcx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff65a75b040
0x7ff65a75b040 <Names>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64146b     <main.main_Next+3>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x4c4f545349505344 5498706386731684676    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff65a75b040
0x7ff65a75b040 <Names>:    0x44    0x53    0x50    0x49    0x53    0x54    0x4f    0x4c
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff65a75b040`. That is the address: `0x7ff65a75b040`. That is the place that we call `Names`. It copies 8 bytes from the memory at `[rbx]` into `rcx`. The number is `0x4c4f545349505344`. Before, `rcx` held `0x4290461`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x4290461` and is now `0x4c4f545349505344`. `rip` was `0x7ff65a641468` and is now `0x7ff65a64146b`. The instruction is 3 bytes long (`48 8b 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a75b040` (`Names`): `44 53 50 49 53 54 4f 4c`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c4f545349505344`.

#### Step 7 of 61, line 60: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x7ff65a64146b <main.main_Next+3>:    call   0x7ff65a643b50 <Read_Sound>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641470     <main.main_Next+8>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676  * r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x10000            65536                * r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2ff90bc`. `r11` was `0x0` and is now `0x2b12`. `rip` was `0x7ff65a64146b` and is now `0x7ff65a641470`. The instruction is 5 bytes long (`e8 e0 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 61: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff65a641470 <main.main_Next+8>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641472     <main.main_Next+10>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676    r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff65a641470` and is now `0x7ff65a641472`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 61, line 62: `jz .main_Skip`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff65a641472 <main.main_Next+10>:    je     0x7ff65a641491 <main.main_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641474     <main.main_Next+12>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c4f545349505344 5498706386731684676    r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff65a641472` and is now `0x7ff65a641474`. The instruction is 2 bytes long (`74 1d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 61, line 63: `lea rcx, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x7ff65a641474 <main.main_Next+12>:    lea    rcx,[rip+0x119b9b]        # 0x7ff65a75b016 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147b     <main.main_Next+19>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff65a75b016     140696056344598        r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b016` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x4c4f545349505344` and is now `0x7ff65a75b016`. `rip` was `0x7ff65a641474` and is now `0x7ff65a64147b`. The instruction is 7 bytes long (`48 8d 0d 9b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 61, line 64: `mov rdx, rbx`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff65a64147b <main.main_Next+19>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147e     <main.main_Next+22>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ff90bc          50303164               cs     0x33               51
* rdx 0x7ff65a75b040     140696056344640        r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff65a75b040`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff65a75b040`. `rip` was `0x7ff65a64147b` and is now `0x7ff65a64147e`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 61, line 65: `mov r8d, [Sound_Wave+4]`

*load the samples per second*

```text
(gdb) x/i $rip
=> 0x7ff65a64147e <main.main_Next+22>:    mov    r8d,DWORD PTR [rip+0x317d57]        # 0x7ff65a9591dc <Sound_Wave+4>
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x22    0x56    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x5622             22050                * rip    0x7ff65a641485     <main.main_Next+29>
  rbx 0x7ff65a75b040     140696056344640        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x7ff65a75b040     140696056344640        r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x22    0x56    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65a9591dc`. It copies 4 bytes from the memory at `[Sound_Wave+4]` into `r8d`. The number is 22050 (in hex `0x5622`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Sound_Wave+4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5622`. `rip` was `0x7ff65a64147e` and is now `0x7ff65a641485`. The instruction is 7 bytes long (`44 8b 05 57 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a9591dc`: `22 56 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22050 (in hex `0x5622`).

#### Step 13 of 61, line 66: `mov r9d, [Sound_Wave]`

*load the number of samples*

```text
(gdb) x/i $rip
=> 0x7ff65a641485 <main.main_Next+29>:    mov    r9d,DWORD PTR [rip+0x317d4c]        # 0x7ff65a9591d8 <Sound_Wave>
(gdb) x/4xb 0x7ff65a9591d8
0x7ff65a9591d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5622             22050                * rip    0x7ff65a64148c     <main.main_Next+36>
  rbx 0x7ff65a75b040     140696056344640      * r9  0x2b12             11026                  eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ff90bc          50303164               cs     0x33               51
  rdx 0x7ff65a75b040     140696056344640        r11 0x2b12             11026                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff65a9d3490
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff65a9591d8
0x7ff65a9591d8 <Sound_Wave>:    0x12    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65a9591d8`. It copies 4 bytes from the memory at `[Sound_Wave]` into `r9d`. The number is 11026 (in hex `0x2b12`). Before, `r9d` held `0`. That old number is gone now. The memory at `[Sound_Wave]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x0` and is now `0x2b12`. `rip` was `0x7ff65a641485` and is now `0x7ff65a64148c`. The instruction is 7 bytes long (`44 8b 0d 4c 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a9591d8`: `12 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11026 (in hex `0x2b12`).

#### Step 14 of 61, line 67: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff65a64148c <main.main_Next+36>:    call   0x7ff65a759b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2b               43                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641491     <main.main_Skip>
  rbx 0x7ff65a75b040     140696056344640      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7b           6290043                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x2b`. `rcx` was `0x7ff65a75b016` and is now `0x5ffdb0`. `rdx` was `0x7ff65a75b040` and is now `0x10000`. `r8` was `0x5622` and is now `0x7ffffffffffffffc`. `r9` was `0x2b12` and is now `0x2042`. `r10` was `0x2ff90bc` and is now `0x5ffa7b`. `r11` was `0x2b12` and is now `0x5ffcb0`. `rip` was `0x7ff65a64148c` and is now `0x7ff65a641491`. The instruction is 5 bytes long (`e8 ff 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 61, line 69: `add rbx, 8`

*go to the next name*

```text
(gdb) x/i $rip
=> 0x7ff65a641491 <main.main_Skip>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641495     <main.main_Skip+4>
* rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff65a75b040`. The processor calculates 0x7ff65a75b040 + 8 = 0x7ff65a75b048 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff65a75b040` and is now `0x7ff65a75b048`. `rip` was `0x7ff65a641491` and is now `0x7ff65a641495`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 70: `lea rax, [Names_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff65a641495 <main.main_Skip+4>:    lea    rax,[rip+0x119bc4]        # 0x7ff65a75b060 <Names_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64149c     <main.main_Skip+11>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b060` goes into `rax`. This is the address of `Names+32`.
- **Registers:**  `rax` was `0x2b` and is now `0x7ff65a75b060`. `rip` was `0x7ff65a641495` and is now `0x7ff65a64149c`. The instruction is 7 bytes long (`48 8d 05 c4 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 71: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff65a64149c <main.main_Skip+11>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64149f     <main.main_Skip+14>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff65a75b048`, with `rax`, which holds `0x7ff65a75b060`. Secretly it subtracts: 0x7ff65a75b048 − 0x7ff65a75b060 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff65a64149c` and is now `0x7ff65a64149f`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 72: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff65a64149f <main.main_Skip+14>:    jb     0x7ff65a641468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641468     <main.main_Next>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff65a64149f` and is now `0x7ff65a641468`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 59: `mov rcx, [rbx]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff65a641468 <main.main_Next>:    mov    rcx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff65a75b048
0x7ff65a75b048 <Names+8>:    0x44    0x53    0x53    0x48    0x4f    0x54    0x47    0x4e
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64146b     <main.main_Next+3>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x4e47544f48535344 5640569757797405508    r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff65a75b048
0x7ff65a75b048 <Names+8>:    0x44    0x53    0x53    0x48    0x4f    0x54    0x47    0x4e
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff65a75b048`. That is the address: `0x7ff65a75b048`. That is the place that we call `Names+8`. It copies 8 bytes from the memory at `[rbx]` into `rcx`. The number is `0x4e47544f48535344`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x4e47544f48535344`. `rip` was `0x7ff65a641468` and is now `0x7ff65a64146b`. The instruction is 3 bytes long (`48 8b 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a75b048` (`Names+8`): `44 53 53 48 4f 54 47 4e`. The lowest byte stands first. Reading does not change them. As a number that is `0x4e47544f48535344`.

#### Step 20 of 61, line 60: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x7ff65a64146b <main.main_Next+3>:    call   0x7ff65a643b50 <Read_Sound>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641470     <main.main_Next+8>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x4e47544f48535344 5640569757797405508  * r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x10000            65536                * r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff65a75b060` and is now `0x1`. `r10` was `0x5ffa7b` and is now `0x2ffbbd8`. `r11` was `0x5ffcb0` and is now `0x2bb7`. `rip` was `0x7ff65a64146b` and is now `0x7ff65a641470`. The instruction is 5 bytes long (`e8 e0 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 61, line 61: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff65a641470 <main.main_Next+8>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641472     <main.main_Next+10>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x4e47544f48535344 5640569757797405508    r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff65a641470` and is now `0x7ff65a641472`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 62: `jz .main_Skip`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff65a641472 <main.main_Next+10>:    je     0x7ff65a641491 <main.main_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641474     <main.main_Next+12>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x4e47544f48535344 5640569757797405508    r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff65a641472` and is now `0x7ff65a641474`. The instruction is 2 bytes long (`74 1d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 61, line 63: `lea rcx, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x7ff65a641474 <main.main_Next+12>:    lea    rcx,[rip+0x119b9b]        # 0x7ff65a75b016 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147b     <main.main_Next+19>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff65a75b016     140696056344598        r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x10000            65536                  r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b016` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x4e47544f48535344` and is now `0x7ff65a75b016`. `rip` was `0x7ff65a641474` and is now `0x7ff65a64147b`. The instruction is 7 bytes long (`48 8d 0d 9b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 61, line 64: `mov rdx, rbx`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff65a64147b <main.main_Next+19>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147e     <main.main_Next+22>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ffbbd8          50314200               cs     0x33               51
* rdx 0x7ff65a75b048     140696056344648        r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff65a75b048`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff65a75b048`. `rip` was `0x7ff65a64147b` and is now `0x7ff65a64147e`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 65: `mov r8d, [Sound_Wave+4]`

*load the samples per second*

```text
(gdb) x/i $rip
=> 0x7ff65a64147e <main.main_Next+22>:    mov    r8d,DWORD PTR [rip+0x317d57]        # 0x7ff65a9591dc <Sound_Wave+4>
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x11    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2b11             11025                * rip    0x7ff65a641485     <main.main_Next+29>
  rbx 0x7ff65a75b048     140696056344648        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x7ff65a75b048     140696056344648        r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x11    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65a9591dc`. It copies 4 bytes from the memory at `[Sound_Wave+4]` into `r8d`. The number is 11025 (in hex `0x2b11`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Sound_Wave+4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2b11`. `rip` was `0x7ff65a64147e` and is now `0x7ff65a641485`. The instruction is 7 bytes long (`44 8b 05 57 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a9591dc`: `11 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11025 (in hex `0x2b11`).

#### Step 26 of 61, line 66: `mov r9d, [Sound_Wave]`

*load the number of samples*

```text
(gdb) x/i $rip
=> 0x7ff65a641485 <main.main_Next+29>:    mov    r9d,DWORD PTR [rip+0x317d4c]        # 0x7ff65a9591d8 <Sound_Wave>
(gdb) x/4xb 0x7ff65a9591d8
0x7ff65a9591d8 <Sound_Wave>:    0xb7    0x2b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2b11             11025                * rip    0x7ff65a64148c     <main.main_Next+36>
  rbx 0x7ff65a75b048     140696056344648      * r9  0x2bb7             11191                  eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x2ffbbd8          50314200               cs     0x33               51
  rdx 0x7ff65a75b048     140696056344648        r11 0x2bb7             11191                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b040
0x5ffe70:    0x0000000000005622    0x0000000000002b12
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff65a9591d8
0x7ff65a9591d8 <Sound_Wave>:    0xb7    0x2b    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65a9591d8`. It copies 4 bytes from the memory at `[Sound_Wave]` into `r9d`. The number is 11191 (in hex `0x2bb7`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. The memory at `[Sound_Wave]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2bb7`. `rip` was `0x7ff65a641485` and is now `0x7ff65a64148c`. The instruction is 7 bytes long (`44 8b 0d 4c 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a9591d8`: `b7 2b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11191 (in hex `0x2bb7`).

#### Step 27 of 61, line 67: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff65a64148c <main.main_Next+36>:    call   0x7ff65a759b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x2b               43                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641491     <main.main_Skip>
  rbx 0x7ff65a75b048     140696056344648      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7b           6290043                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 43 (in hex `0x2b`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x2b`. `rcx` was `0x7ff65a75b016` and is now `0x5ffdb0`. `rdx` was `0x7ff65a75b048` and is now `0x10000`. `r8` was `0x2b11` and is now `0x7ffffffffffffffc`. `r9` was `0x2bb7` and is now `0x2042`. `r10` was `0x2ffbbd8` and is now `0x5ffa7b`. `r11` was `0x2bb7` and is now `0x5ffcb0`. `rip` was `0x7ff65a64148c` and is now `0x7ff65a641491`. The instruction is 5 bytes long (`e8 ff 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 61, line 69: `add rbx, 8`

*go to the next name*

```text
(gdb) x/i $rip
=> 0x7ff65a641491 <main.main_Skip>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x2b               43                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641495     <main.main_Skip+4>
* rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rbx` held `0x7ff65a75b048`. The processor calculates 0x7ff65a75b048 + 8 = 0x7ff65a75b050 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff65a75b048` and is now `0x7ff65a75b050`. `rip` was `0x7ff65a641491` and is now `0x7ff65a641495`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 61, line 70: `lea rax, [Names_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff65a641495 <main.main_Skip+4>:    lea    rax,[rip+0x119bc4]        # 0x7ff65a75b060 <Names_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64149c     <main.main_Skip+11>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b060` goes into `rax`. This is the address of `Names+32`.
- **Registers:**  `rax` was `0x2b` and is now `0x7ff65a75b060`. `rip` was `0x7ff65a641495` and is now `0x7ff65a64149c`. The instruction is 7 bytes long (`48 8d 05 c4 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 71: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff65a64149c <main.main_Skip+11>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64149f     <main.main_Skip+14>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff65a75b050`, with `rax`, which holds `0x7ff65a75b060`. Secretly it subtracts: 0x7ff65a75b050 − 0x7ff65a75b060 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff65a64149c` and is now `0x7ff65a64149f`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 72: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff65a64149f <main.main_Skip+14>:    jb     0x7ff65a641468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641468     <main.main_Next>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff65a64149f` and is now `0x7ff65a641468`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 61, line 59: `mov rcx, [rbx]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff65a641468 <main.main_Next>:    mov    rcx,QWORD PTR [rbx]
(gdb) x/8xb 0x7ff65a75b050
0x7ff65a75b050 <Names+16>:    0x44    0x53    0x44    0x4f    0x52    0x4f    0x50    0x4e
(gdb) stepi
(gdb) info registers
  rax 0x7ff65a75b060     140696056344672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64146b     <main.main_Next+3>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
* rcx 0x4e504f524f445344 5643097548031021892    r10 0x5ffa7b           6290043                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff65a75b050
0x7ff65a75b050 <Names+16>:    0x44    0x53    0x44    0x4f    0x52    0x4f    0x50    0x4e
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff65a75b050`. That is the address: `0x7ff65a75b050`. That is the place that we call `Names+16`. It copies 8 bytes from the memory at `[rbx]` into `rcx`. The number is `0x4e504f524f445344`. Before, `rcx` held `0x5ffdb0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x4e504f524f445344`. `rip` was `0x7ff65a641468` and is now `0x7ff65a64146b`. The instruction is 3 bytes long (`48 8b 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a75b050` (`Names+16`): `44 53 44 4f 52 4f 50 4e`. The lowest byte stands first. Reading does not change them. As a number that is `0x4e504f524f445344`.

#### Step 33 of 61, line 60: `call Read_Sound`

*read the lump*

```text
(gdb) x/i $rip
=> 0x7ff65a64146b <main.main_Next+3>:    call   0x7ff65a643b50 <Read_Sound>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641470     <main.main_Next+8>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x4e504f524f445344 5643097548031021892  * r10 0x3038b88          50563976               cs     0x33               51
  rdx 0x10000            65536                * r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `Read_Sound`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff65a75b060` and is now `0x1`. `r10` was `0x5ffa7b` and is now `0x3038b88`. `r11` was `0x5ffcb0` and is now `0x8e13`. `rip` was `0x7ff65a64146b` and is now `0x7ff65a641470`. The instruction is 5 bytes long (`e8 e0 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 61, line 61: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff65a641470 <main.main_Next+8>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641472     <main.main_Next+10>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x4e504f524f445344 5643097548031021892    r10 0x3038b88          50563976               cs     0x33               51
  rdx 0x10000            65536                  r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff65a641470` and is now `0x7ff65a641472`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 61, line 62: `jz .main_Skip`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff65a641472 <main.main_Next+10>:    je     0x7ff65a641491 <main.main_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a641474     <main.main_Next+12>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x4e504f524f445344 5643097548031021892    r10 0x3038b88          50563976               cs     0x33               51
  rdx 0x10000            65536                  r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff65a641472` and is now `0x7ff65a641474`. The instruction is 2 bytes long (`74 1d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 61, line 63: `lea rcx, [Form]`

*load address of the form*

```text
(gdb) x/i $rip
=> 0x7ff65a641474 <main.main_Next+12>:    lea    rcx,[rip+0x119b9b]        # 0x7ff65a75b016 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147b     <main.main_Next+19>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff65a75b016     140696056344598        r10 0x3038b88          50563976               cs     0x33               51
  rdx 0x10000            65536                  r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff65a75b016` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x4e504f524f445344` and is now `0x7ff65a75b016`. `rip` was `0x7ff65a641474` and is now `0x7ff65a64147b`. The instruction is 7 bytes long (`48 8d 0d 9b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 61, line 64: `mov rdx, rbx`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff65a64147b <main.main_Next+19>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff65a64147e     <main.main_Next+22>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x3038b88          50563976               cs     0x33               51
* rdx 0x7ff65a75b050     140696056344656        r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff65a75b050`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff65a75b050`. `rip` was `0x7ff65a64147b` and is now `0x7ff65a64147e`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 65: `mov r8d, [Sound_Wave+4]`

*load the samples per second*

```text
(gdb) x/i $rip
=> 0x7ff65a64147e <main.main_Next+22>:    mov    r8d,DWORD PTR [rip+0x317d57]        # 0x7ff65a9591dc <Sound_Wave+4>
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x22    0x56    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x5622             22050                * rip    0x7ff65a641485     <main.main_Next+29>
  rbx 0x7ff65a75b050     140696056344656        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff65a75b016     140696056344598        r10 0x3038b88          50563976               cs     0x33               51
  rdx 0x7ff65a75b050     140696056344656        r11 0x8e13             36371                  ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74e360           7660384                es     0x2b               43
  rbp 0x7ff65a9d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74def0           7659248                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff65a75b048
0x5ffe70:    0x0000000000002b11    0x0000000000002bb7
0x5ffe80:    0x00007ff65a9d3490    0x00007ff65a6410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff65a9591dc
0x7ff65a9591dc <Sound_Wave+4>:    0x22    0x56    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff65a9591dc`. It copies 4 bytes from the memory at `[Sound_Wave+4]` into `r8d`. The number is 22050 (in hex `0x5622`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[Sound_Wave+4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5622`. `rip` was `0x7ff65a64147e` and is now `0x7ff65a641485`. The instruction is 7 bytes long (`44 8b 05 57 7d 31 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff65a9591dc`: `22 56 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22050 (in hex `0x5622`).

**This page shows the steps 1 to 38 of the 61 steps of `list`.** You find all of them in the extra book [67-sound.pdf](../textbook/steps/67-sound.pdf).

---

## More Programs

The extra book [67-sound.pdf](../textbook/steps/67-sound.pdf) shows the steps of the other programs of this chapter, too: `board` (687), `broken` (58), `coin` (89), `fixed` (60), `hit` (94), `laser` (90), `tone` (82).

[Back to Week 96](WEEK096.md)
