# Week 80a: Every Line and Every Step in GDB

This is the second notebook of [Week 80](WEEK080.md), *Colors, Patches and Textures: Pictures from 1993*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Shows the 256 colors of the game.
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
extern Find_Lump                                                ; finds a lump by its name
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
  db        "256 colors", 0                                     ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; here are the colors
  align     8                                                   ; begin at a multiple of 8
Name_Colors:
  dq        "PLAYPAL"                                           ; name of the lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws all colors as a board with 16 rows.
;
; @details Three bytes for each color: red, green and blue.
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
  mov       rcx, [Name_Colors]                                  ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .main_Close                                         ; branch if not
  mov       rbx, [rax+Lump.address]                             ; keep the address of the bytes
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin with color 0
.main_Color:
  lea       eax, [r12+r12*2]                                    ; three bytes for each color
  movzx     r10d, byte [rbx+rax+2]                              ; load blue
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax+1]                                   ; load green
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax]                                     ; load red
  or        r10d, 0xFF000000                                    ; it is not clear
  mov       [rsp+32], r10d                                      ; the color is place 5
  mov       eax, r12d                                           ; copy the number
  and       eax, 15                                             ; its column
  imul      ecx, eax, 24                                        ; X of the box
  add       ecx, 128                                            ; the board is in the middle
  mov       eax, r12d                                           ; copy the number
  shr       eax, 4                                              ; its row
  imul      edx, eax, 24                                        ; Y of the box
  add       edx, 8                                              ; a little below the edge
  mov       r8d, 22                                             ; load the width
  mov       r9d, 22                                             ; load the height
  call      DrawRectangle                                       ; draw the box
  inc       r12d                                                ; go to the next color
  cmp       r12d, 256                                           ; compare with their number
  jb        .main_Color                                         ; repeat for all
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
| 19       | `extern Find_Lump`              | `Find_Lump` is not in this file. The linker finds it in another file. |
| 20       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 24       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "256 colors", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 34       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `align 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 36       | `Name_Colors:`                  | A name for the memory that follows. In the code, `Name_Colors` is the address of its first byte, and `[Name_Colors]` is what lies there. |
| 37       | `dq "PLAYPAL"`                  | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 43       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `main:`                         | The function `main` begins here. What it does: Draws all colors as a board with 16 rows. |
| 54       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 55       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 56       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 58       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 60       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `mov rcx, [Name_Colors]`        | It goes to the memory at the place that is called `Name_Colors`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 63       | `call Find_Lump`                | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 64       | `test rax, rax`                 | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 65       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 66       | `mov rbx, [rax+Lump.address]`   | It goes to the memory at the address in `rax` plus the distance of the field `Lump.address`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 67       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 69       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `xor r12d, r12d`                | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 72       | `.main_Color:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Color`. |
| 73       | `lea eax, [r12+r12*2]`          | It works out the address in `r12` plus `r12` times 2 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `movzx r10d, byte [rbx+rax+2]`  | It copies the number in memory at the address in `rbx` plus `rax` plus 2 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 75       | `shl r10d, 8`                   | It moves all bits of `r10d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 76       | `mov r10b, [rbx+rax+1]`         | It goes to the memory at the address in `rbx` plus `rax` plus 1, reads 1 byte and copies them into `r10b`. The memory keeps its number. The old number in `r10b` is gone. No flag changes. |
| 77       | `shl r10d, 8`                   | It moves all bits of `r10d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 78       | `mov r10b, [rbx+rax]`           | It goes to the memory at the address in `rbx` plus `rax`, reads 1 byte and copies them into `r10b`. The memory keeps its number. The old number in `r10b` is gone. No flag changes. |
| 79       | `or r10d, 0xFF000000`           | It sets every bit of `r10d` to 1 where the number `0xFF000000` (4278190080) has a 1, and leaves the others alone. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 80       | `mov [rsp+32], r10d`            | It copies the number in `r10d` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 81       | `mov eax, r12d`                 | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 82       | `and eax, 15`                   | It keeps the bits of `eax` where the number 15 also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 83       | `imul ecx, eax, 24`             | It multiplies the number in `eax` by 24 and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 84       | `add ecx, 128`                  | It adds the number 128 to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 85       | `mov eax, r12d`                 | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 86       | `shr eax, 4`                    | It moves all bits of `eax` 4 places to the right. Zeros come in at the left. That is the same as dividing by 16, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 87       | `imul edx, eax, 24`             | It multiplies the number in `eax` by 24 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `add edx, 8`                    | It adds the number 8 to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 89       | `mov r8d, 22`                   | It puts the number 22 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 90       | `mov r9d, 22`                   | It puts the number 22 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 91       | `call DrawRectangle`            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 92       | `inc r12d`                      | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 93       | `cmp r12d, 256`                 | It compares the number in `r12d` (4 bytes) with the number 256. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 94       | `jb .main_Color`                | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Color`. If no, it simply goes on with the next line. |
| 95       | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 96       | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 97       | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 98       | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 99       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 100      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 101      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 102      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK080
PS> ..\engine\build.ps1 colors
Built: colors.exe
PS> gdb -q .\colors.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7648c1450 in main ()
(gdb) x/i $rip
=> 0x7ff7648c1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 80 colors
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 71, line 55: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff764c535d0     140700524295632        r8  0x69f770           6944624              * rip    0x7ff7648c1451     <main+1>
  rbx 0x7ff764c53490     140700524295312        r9  0x699d98           6921624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4b0d7ad0e510     82521267168528         cs     0x33               51
  rdx 0x698c40           6917184                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff764c53490    0x00007ff7648c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7649d8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff764c53490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7648c1450` and is now `0x7ff7648c1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 c5 64 f7 7f 00 00`. As a number that is `0x7ff764c53490`.

#### Step 2 of 71, line 56: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff764c535d0     140700524295632        r8  0x69f770           6944624              * rip    0x7ff7648c1453     <main+3>
  rbx 0x7ff764c53490     140700524295312        r9  0x699d98           6921624                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x4b0d7ad0e510     82521267168528         cs     0x33               51
  rdx 0x698c40           6917184                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff764c53490
0x5ffe88:    0x00007ff7648c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7649d8140    0x00000000005ffedc
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7648c1451` and is now `0x7ff7648c1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 71, line 57: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c1453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff764c535d0     140700524295632        r8  0x69f770           6944624              * rip    0x7ff7648c1457     <main+7>
  rbx 0x7ff764c53490     140700524295312        r9  0x699d98           6921624              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x4b0d7ad0e510     82521267168528         cs     0x33               51
  rdx 0x698c40           6917184                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff7648c1453` and is now `0x7ff7648c1457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 71, line 58: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7648c1457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff7649db000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff764c535d0     140700524295632        r8  0x69f770           6944624              * rip    0x7ff7648c145e     <main+14>
  rbx 0x7ff764c53490     140700524295312        r9  0x699d98           6921624                eflags 0x202              [ IF ]
* rcx 0x7ff7649db000     140700521705472        r10 0x4b0d7ad0e510     82521267168528         cs     0x33               51
  rdx 0x698c40           6917184                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7649db000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7649db000`. `rip` was `0x7ff7648c1457` and is now `0x7ff7648c145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 71, line 59: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7648c145e <main+14>:    call   0x7ff7648c37a0 <Open_Screen>
(gdb) nexti
[New Thread 26456.0x1c34]
[New Thread 26456.0x1414]
[New Thread 26456.0x28a4]
[New Thread 26456.0x2490]
[Thread 26456.0x2490 exited with code 0]
[New Thread 26456.0x68d4]
[New Thread 26456.0x1b1c]
[New Thread 26456.0x838]
[New Thread 26456.0x59fc]
[Thread 26456.0x59fc exited with code 0]
[Thread 26456.0x68d4 exited with code 1]
[New Thread 26456.0x4bc4]
[New Thread 26456.0x56c0]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7648c1463     <main+19>
  rbx 0x7ff764c53490     140700524295312      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff764c535d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7649db000` and is now `0x3c`. `rdx` was `0x698c40` and is now `0x71c18690`. `r8` was `0x69f770` and is now `0xe3830d20`. `r9` was `0x699d98` and is now `0xbeeb8da01859f727`. `r10` was `0x4b0d7ad0e510` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7648c145e` and is now `0x7ff7648c1463`. The instruction is 5 bytes long (`e8 3d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 71, line 60: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7648c1463 <main+19>:    lea    rcx,[rip+0x119ba1]        # 0x7ff7649db00b <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7648c146a     <main+26>
  rbx 0x7ff764c53490     140700524295312        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x7ff7649db00b     140700521705483        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7649db00b` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff7649db00b`. `rip` was `0x7ff7648c1463` and is now `0x7ff7648c146a`. The instruction is 7 bytes long (`48 8d 0d a1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 71, line 61: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff7648c146a <main+26>:    call   0x7ff7648c4a5c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c146f     <main+31>
  rbx 0x7ff764c53490     140700524295312      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0xcd08461          214991969            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff7649db00b` and is now `0xcd08461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7648c146a` and is now `0x7ff7648c146f`. The instruction is 5 bytes long (`e8 ed 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 71, line 62: `mov rcx, [Name_Colors]`

*load the name of the lump*

```text
(gdb) x/i $rip
=> 0x7ff7648c146f <main+31>:    mov    rcx,QWORD PTR [rip+0x119bb2]        # 0x7ff7649db028 <Name_Colors>
(gdb) x/8xb 0x7ff7649db028
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1476     <main+38>
  rbx 0x7ff764c53490     140700524295312        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x4c415059414c50   21463911580650576      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff7649db028
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7649db028`. That is the place that we call `Name_Colors`. It copies 8 bytes from the memory at `[Name_Colors]` into `rcx`. The number is `0x4c415059414c50`. Before, `rcx` held `0xcd08461`. That old number is gone now. The memory at `[Name_Colors]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0xcd08461` and is now `0x4c415059414c50`. `rip` was `0x7ff7648c146f` and is now `0x7ff7648c1476`. The instruction is 7 bytes long (`48 8b 0d b2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7649db028` (`Name_Colors`): `50 4c 41 59 50 41 4c 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c415059414c50`.

#### Step 9 of 71, line 63: `call Find_Lump`

*find it*

```text
(gdb) x/i $rip
=> 0x7ff7648c1476 <main+38>:    call   0x7ff7648c4b44 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x7ff764be8498     140700523857048        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c147b     <main+43>
  rbx 0x7ff764c53490     140700524295312        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x4c415059414c50   21463911580650576    * r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff764be6398     140700523848600        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff764be8498`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x7ff764be8498`. `r10` was `0x0` and is now `0xe1a`. `r11` was `0x0` and is now `0x7ff764be6398`. `rip` was `0x7ff7648c1476` and is now `0x7ff7648c147b`. The instruction is 5 bytes long (`e8 c9 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 71, line 64: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x7ff7648c147b <main+43>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff764be8498     140700523857048        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c147e     <main+46>
  rbx 0x7ff764c53490     140700524295312        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x4c415059414c50   21463911580650576      r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff764be6398     140700523848600        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `rax`, which holds `0x7ff764be8498`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7648c147b` and is now `0x7ff7648c147e`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 71, line 65: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7648c147e <main+46>:    je     0x7ff7648c14f6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x7ff764be8498     140700523857048        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1480     <main+48>
  rbx 0x7ff764c53490     140700524295312        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c415059414c50   21463911580650576      r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff764be6398     140700523848600        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7648c147e` and is now `0x7ff7648c1480`. The instruction is 2 bytes long (`74 76`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 71, line 66: `mov rbx, [rax+Lump.address]`

*keep the address of the bytes*

```text
(gdb) x/i $rip
=> 0x7ff7648c1480 <main+48>:    mov    rbx,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x7ff764be84a0
0x7ff764be84a0 <Lumps+8456>:    0x6c    0x7e    0xa3    0x0b    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff764be8498     140700523857048        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1484     <main.main_Next>
* rbx 0xba37e6c          195264108              r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x4c415059414c50   21463911580650576      r10 0xe1a              3610                   cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff764be6398     140700523848600        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff764be84a0
0x7ff764be84a0 <Lumps+8456>:    0x6c    0x7e    0xa3    0x0b    0x00    0x00    0x00    0x00
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff764be8498`. It calculates `rax+0x8` and gets `0x7ff764be84a0`. It copies 8 bytes from the memory at `[rax+Lump.address]` into `rbx`. The number is 195264108 (in hex `0xba37e6c`). Before, `rbx` held `0x7ff764c53490`. That old number is gone now. The memory at `[rax+Lump.address]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff764c53490` and is now `0xba37e6c`. `rip` was `0x7ff7648c1480` and is now `0x7ff7648c1484`. The instruction is 4 bytes long (`48 8b 58 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff764be84a0`: `6c 7e a3 0b 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 195264108 (in hex `0xba37e6c`).

#### Step 13 of 71, line 68: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7648c1484 <main.main_Next>:    call   0x7ff7648c37c5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1489     <main.main_Next+5>
  rbx 0xba37e6c          195264108            * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff764be8498` and is now `0x1`. `rcx` was `0x4c415059414c50` and is now `0x5ffdb0`. `rdx` was `0x10000` and is now `0x0`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xe1a` and is now `0x0`. `r11` was `0x7ff764be6398` and is now `0x246`. `rip` was `0x7ff7648c1484` and is now `0x7ff7648c1489`. The instruction is 5 bytes long (`e8 3c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 71, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7648c1489 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c148b     <main.main_Next+7>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7648c1489` and is now `0x7ff7648c148b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 71, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7648c148b <main.main_Next+7>:    je     0x7ff7648c14f6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c148d     <main.main_Next+9>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7648c148b` and is now `0x7ff7648c148d`. The instruction is 2 bytes long (`74 69`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 71, line 71: `xor r12d, r12d`

*begin with color 0*

```text
(gdb) x/i $rip
=> 0x7ff7648c148d <main.main_Next+9>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1490     <main.main_Color>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `1`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7648c148d` and is now `0x7ff7648c1490`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 71, line 73: `lea eax, [r12+r12*2]`

*three bytes for each color*

```text
(gdb) x/i $rip
=> 0x7ff7648c1490 <main.main_Color>:    lea    eax,[r12+r12*2]
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1494     <main.main_Color+4>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `0` and `r12` holds `0`. The result `0` goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7648c1490` and is now `0x7ff7648c1494`. The instruction is 4 bytes long (`43 8d 04 64`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 71, line 74: `movzx r10d, byte [rbx+rax+2]`

*load blue*

```text
(gdb) x/i $rip
=> 0x7ff7648c1494 <main.main_Color+4>:    movzx  r10d,BYTE PTR [rbx+rax*1+0x2]
(gdb) x/1xb 0xba37e6e
0xba37e6e:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c149a     <main.main_Color+10>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e6e
0xba37e6e:    0x00
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `0`. It calculates `rbx+rax+0x2` and gets `0xba37e6e`. It takes the small number `0` from the memory at `[rbx+rax+2]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff7648c1494` and is now `0x7ff7648c149a`. The instruction is 6 bytes long (`44 0f b6 54 03 02`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e6e`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 19 of 71, line 75: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x7ff7648c149a <main.main_Color+10>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c149e     <main.main_Color+14>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7648c149a` and is now `0x7ff7648c149e`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 71, line 76: `mov r10b, [rbx+rax+1]`

*load green*

```text
(gdb) x/i $rip
=> 0x7ff7648c149e <main.main_Color+14>:    mov    r10b,BYTE PTR [rbx+rax*1+0x1]
(gdb) x/1xb 0xba37e6d
0xba37e6d:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14a3     <main.main_Color+19>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e6d
0xba37e6d:    0x00
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `0`. It calculates `rbx+rax+0x1` and gets `0xba37e6d`. It copies 1 byte from the memory at `[rbx+rax+1]` into `r10b`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+rax+1]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `rip` was `0x7ff7648c149e` and is now `0x7ff7648c14a3`. The instruction is 5 bytes long (`44 8a 54 03 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e6d`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 71, line 77: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x7ff7648c14a3 <main.main_Color+19>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14a7     <main.main_Color+23>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7648c14a3` and is now `0x7ff7648c14a7`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 71, line 78: `mov r10b, [rbx+rax]`

*load red*

```text
(gdb) x/i $rip
=> 0x7ff7648c14a7 <main.main_Color+23>:    mov    r10b,BYTE PTR [rbx+rax*1]
(gdb) x/1xb 0xba37e6c
0xba37e6c:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14ab     <main.main_Color+27>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e6c
0xba37e6c:    0x00
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `0`. It calculates `rbx+rax` and gets `0xba37e6c`. It copies 1 byte from the memory at `[rbx+rax]` into `r10b`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+rax]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `rip` was `0x7ff7648c14a7` and is now `0x7ff7648c14ab`. The instruction is 4 bytes long (`44 8a 14 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e6c`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 23 of 71, line 79: `or r10d, 0xFF000000`

*it is not clear*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ab <main.main_Color+27>:    or     r10d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14b2     <main.main_Color+34>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x286              [ PF SF IF ]
  rcx 0x5ffdb0           6290864              * r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r10` was `0x0` and is now `0xff000000`. `rip` was `0x7ff7648c14ab` and is now `0x7ff7648c14b2`. The instruction is 7 bytes long (`41 81 ca 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 71, line 80: `mov [rsp+32], r10d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff7648c14b2 <main.main_Color+34>:    mov    DWORD PTR [rsp+0x20],r10d
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14b7     <main.main_Color+39>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x286              [ PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x00    0x00    0x00    0xff
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `r10d` into the memory at `[rsp+32]`. The number is `0xff000000` (with a sign that is -16777216). Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now. `r10d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7648c14b2` and is now `0x7ff7648c14b7`. The instruction is 5 bytes long (`44 89 54 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `00 00 00 ff`. The lowest byte stands first. As a number that is `0xff000000` (with a sign that is -16777216).

#### Step 25 of 71, line 81: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14b7 <main.main_Color+39>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14ba     <main.main_Color+42>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x286              [ PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7648c14b7` and is now `0x7ff7648c14ba`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 71, line 82: `and eax, 15`

*its column*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ba <main.main_Color+42>:    and    eax,0xf
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14bd     <main.main_Color+45>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7648c14ba` and is now `0x7ff7648c14bd`. The instruction is 3 bytes long (`83 e0 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 71, line 83: `imul ecx, eax, 24`

*X of the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14bd <main.main_Color+45>:    imul   ecx,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14c0     <main.main_Color+48>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x0`. `rip` was `0x7ff7648c14bd` and is now `0x7ff7648c14c0`. The instruction is 3 bytes long (`6b c8 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 71, line 84: `add ecx, 128`

*the board is in the middle*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c0 <main.main_Color+48>:    add    ecx,0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14c6     <main.main_Color+54>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `ecx` held `0`. The processor calculates 0 + 128 = 128 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x0` and is now `0x80`. `rip` was `0x7ff7648c14c0` and is now `0x7ff7648c14c6`. The instruction is 6 bytes long (`81 c1 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 71, line 85: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c6 <main.main_Color+54>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14c9     <main.main_Color+57>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7648c14c6` and is now `0x7ff7648c14c9`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 71, line 86: `shr eax, 4`

*its row*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c9 <main.main_Color+57>:    shr    eax,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14cc     <main.main_Color+60>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `eax` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7648c14c9` and is now `0x7ff7648c14cc`. The instruction is 3 bytes long (`c1 e8 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 71, line 87: `imul edx, eax, 24`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14cc <main.main_Color+60>:    imul   edx,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14cf     <main.main_Color+63>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7648c14cc` and is now `0x7ff7648c14cf`. The instruction is 3 bytes long (`6b d0 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 71, line 88: `add edx, 8`

*a little below the edge*

```text
(gdb) x/i $rip
=> 0x7ff7648c14cf <main.main_Color+63>:    add    edx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14d2     <main.main_Color+66>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
* rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 8 = 8 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x8`. `rip` was `0x7ff7648c14cf` and is now `0x7ff7648c14d2`. The instruction is 3 bytes long (`83 c2 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 71, line 89: `mov r8d, 22`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7648c14d2 <main.main_Color+66>:    mov    r8d,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x16               22                   * rip    0x7ff7648c14d8     <main.main_Color+72>
  rbx 0xba37e6c          195264108              r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x16`. `rip` was `0x7ff7648c14d2` and is now `0x7ff7648c14d8`. The instruction is 6 bytes long (`41 b8 16 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 71, line 90: `mov r9d, 22`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7648c14d8 <main.main_Color+72>:    mov    r9d,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x16               22                   * rip    0x7ff7648c14de     <main.main_Color+78>
  rbx 0xba37e6c          195264108            * r9  0x16               22                     eflags 0x202              [ IF ]
  rcx 0x80               128                    r10 0xff000000         4278190080             cs     0x33               51
  rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x16`. `rip` was `0x7ff7648c14d8` and is now `0x7ff7648c14de`. The instruction is 6 bytes long (`41 b9 16 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 71, line 91: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14de <main.main_Color+78>:    call   0x7ff7649791d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x95848d0          156780752            * rip    0x7ff7648c14e3     <main.main_Color+83>
  rbx 0xba37e6c          195264108            * r9  0x95848d0          156780752              eflags 0x202              [ IF ]
* rcx 0x7ff764c4b048     140700524261448      * r10 0x960b000          157331456              cs     0x33               51
* rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x80` and is now `0x7ff764c4b048`. `rdx` was `0x8` and is now `0x95848d0`. `r8` was `0x16` and is now `0x95848d0`. `r9` was `0x16` and is now `0x95848d0`. `r10` was `0xff000000` and is now `0x960b000`. `rip` was `0x7ff7648c14de` and is now `0x7ff7648c14e3`. The instruction is 5 bytes long (`e8 ed 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 71, line 92: `inc r12d`

*go to the next color*

```text
(gdb) x/i $rip
=> 0x7ff7648c14e3 <main.main_Color+83>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14e6     <main.main_Color+86>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x202              [ IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7648c14e3` and is now `0x7ff7648c14e6`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 71, line 93: `cmp r12d, 256`

*compare with their number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14e6 <main.main_Color+86>:    cmp    r12d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14ed     <main.main_Color+93>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number 256 (in hex `0x100`). Secretly it subtracts: 1 − 256 = -255. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7648c14e6` and is now `0x7ff7648c14ed`. The instruction is 7 bytes long (`41 81 fc 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 71, line 94: `jb .main_Color`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ed <main.main_Color+93>:    jb     0x7ff7648c1490 <main.main_Color>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c1490     <main.main_Color>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Color`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7648c14ed` and is now `0x7ff7648c1490`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 71, line 73: `lea eax, [r12+r12*2]`

*three bytes for each color*

```text
(gdb) x/i $rip
=> 0x7ff7648c1490 <main.main_Color>:    lea    eax,[r12+r12*2]
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c1494     <main.main_Color+4>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `1` and `r12` holds `1`. The result `3` goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rip` was `0x7ff7648c1490` and is now `0x7ff7648c1494`. The instruction is 4 bytes long (`43 8d 04 64`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 71, line 74: `movzx r10d, byte [rbx+rax+2]`

*load blue*

```text
(gdb) x/i $rip
=> 0x7ff7648c1494 <main.main_Color+4>:    movzx  r10d,BYTE PTR [rbx+rax*1+0x2]
(gdb) x/1xb 0xba37e71
0xba37e71:    0x0b
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c149a     <main.main_Color+10>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xb                11                     cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e71
0xba37e71:    0x0b
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `3`. It calculates `rbx+rax+0x2` and gets `0xba37e71`. It takes the small number 11 (in hex `0xb`) from the memory at `[rbx+rax+2]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 11 (in hex `0xb`).
- **Registers:**  `r10` was `0x960b000` and is now `0xb`. `rip` was `0x7ff7648c1494` and is now `0x7ff7648c149a`. The instruction is 6 bytes long (`44 0f b6 54 03 02`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e71`: `0b`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 71, line 75: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x7ff7648c149a <main.main_Color+10>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c149e     <main.main_Color+14>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x206              [ PF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xb00              2816                   cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 1011 before = 110000 0000 0000 0000 0000 1011 0000 0000 after = 2816`
- **Registers:**  `r10` was `0xb` and is now `0xb00`. `rip` was `0x7ff7648c149a` and is now `0x7ff7648c149e`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 71, line 76: `mov r10b, [rbx+rax+1]`

*load green*

```text
(gdb) x/i $rip
=> 0x7ff7648c149e <main.main_Color+14>:    mov    r10b,BYTE PTR [rbx+rax*1+0x1]
(gdb) x/1xb 0xba37e70
0xba37e70:    0x17
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c14a3     <main.main_Color+19>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x206              [ PF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xb17              2839                   cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e70
0xba37e70:    0x17
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `3`. It calculates `rbx+rax+0x1` and gets `0xba37e70`. It copies 1 byte from the memory at `[rbx+rax+1]` into `r10b`. The number is 23 (in hex `0x17`). Before, `r10b` held `0`. That old number is gone now. The memory at `[rbx+rax+1]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `r10` was `0xb00` and is now `0xb17`. `rip` was `0x7ff7648c149e` and is now `0x7ff7648c14a3`. The instruction is 5 bytes long (`44 8a 54 03 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e70`: `17`. The lowest byte stands first. Reading does not change them.

#### Step 43 of 71, line 77: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x7ff7648c14a3 <main.main_Color+19>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c14a7     <main.main_Color+23>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x206              [ PF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xb1700            726784                 cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 1011 0001 0111 before = 28390000 0000 0000 1011 0001 0111 0000 0000 after = 726784`
- **Registers:**  `r10` was `0xb17` and is now `0xb1700`. `rip` was `0x7ff7648c14a3` and is now `0x7ff7648c14a7`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 71, line 78: `mov r10b, [rbx+rax]`

*load red*

```text
(gdb) x/i $rip
=> 0x7ff7648c14a7 <main.main_Color+23>:    mov    r10b,BYTE PTR [rbx+rax*1]
(gdb) x/1xb 0xba37e6f
0xba37e6f:    0x1f
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c14ab     <main.main_Color+27>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x206              [ PF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xb171f            726815                 cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/1xb 0xba37e6f
0xba37e6f:    0x1f
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds 195264108 (in hex `0xba37e6c`) and `rax` holds `3`. It calculates `rbx+rax` and gets `0xba37e6f`. It copies 1 byte from the memory at `[rbx+rax]` into `r10b`. The number is 31 (in hex `0x1f`). Before, `r10b` held `0`. That old number is gone now. The memory at `[rbx+rax]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `r10` was `0xb1700` and is now `0xb171f`. `rip` was `0x7ff7648c14a7` and is now `0x7ff7648c14ab`. The instruction is 4 bytes long (`44 8a 14 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xba37e6f`: `1f`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 71, line 79: `or r10d, 0xFF000000`

*it is not clear*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ab <main.main_Color+27>:    or     r10d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c14b2     <main.main_Color+34>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x282              [ SF IF ]
  rcx 0x7ff764c4b048     140700524261448      * r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff000000    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 1011 0001 0111 0001 1111 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 1011 0001 0111 0001 1111 result = -16050401`
- **Registers:**  `r10` was `0xb171f` and is now `0xff0b171f`. `rip` was `0x7ff7648c14ab` and is now `0x7ff7648c14b2`. The instruction is 7 bytes long (`41 81 ca 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 71, line 80: `mov [rsp+32], r10d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff7648c14b2 <main.main_Color+34>:    mov    DWORD PTR [rsp+0x20],r10d
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x00    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x95848d0          156780752            * rip    0x7ff7648c14b7     <main.main_Color+39>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x282              [ SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x1f    0x17    0x0b    0xff
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `r10d` into the memory at `[rsp+32]`. The number is `0xff0b171f` (with a sign that is -16050401). Before, the memory at `[rsp+32]` held `0xff000000`. That old number is gone now. `r10d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7648c14b2` and is now `0x7ff7648c14b7`. The instruction is 5 bytes long (`44 89 54 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `00 00 00 ff` and are now `1f 17 0b ff`. The lowest byte stands first. As a number that is `0xff0b171f` (with a sign that is -16050401).

#### Step 47 of 71, line 81: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14b7 <main.main_Color+39>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14ba     <main.main_Color+42>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x282              [ SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. Before, `eax` held `3`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0x1`. `rip` was `0x7ff7648c14b7` and is now `0x7ff7648c14ba`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 71, line 82: `and eax, 15`

*its column*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ba <main.main_Color+42>:    and    eax,0xf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14bd     <main.main_Color+45>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x202              [ IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7648c14ba` and is now `0x7ff7648c14bd`. The instruction is 3 bytes long (`83 e0 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 71, line 83: `imul ecx, eax, 24`

*X of the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14bd <main.main_Color+45>:    imul   ecx,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14c0     <main.main_Color+48>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x206              [ PF IF ]
* rcx 0x18               24                     r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 1 × 24 = 24. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff764c4b048` and is now `0x18`. `rip` was `0x7ff7648c14bd` and is now `0x7ff7648c14c0`. The instruction is 3 bytes long (`6b c8 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 71, line 84: `add ecx, 128`

*the board is in the middle*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c0 <main.main_Color+48>:    add    ecx,0x80
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14c6     <main.main_Color+54>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x202              [ IF ]
* rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `ecx` held 24 (in hex `0x18`). The processor calculates 24 + 128 = 152 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x18` and is now `0x98`. `rip` was `0x7ff7648c14c0` and is now `0x7ff7648c14c6`. The instruction is 6 bytes long (`81 c1 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 71, line 85: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c6 <main.main_Color+54>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14c9     <main.main_Color+57>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x202              [ IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7648c14c6` and is now `0x7ff7648c14c9`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 71, line 86: `shr eax, 4`

*its row*

```text
(gdb) x/i $rip
=> 0x7ff7648c14c9 <main.main_Color+57>:    shr    eax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x95848d0          156780752            * rip    0x7ff7648c14cc     <main.main_Color+60>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x246              [ PF ZF IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `eax` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7648c14c9` and is now `0x7ff7648c14cc`. The instruction is 3 bytes long (`c1 e8 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 71, line 87: `imul edx, eax, 24`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14cc <main.main_Color+60>:    imul   edx,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x95848d0          156780752            * rip    0x7ff7648c14cf     <main.main_Color+63>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x206              [ PF IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x95848d0` and is now `0x0`. `rip` was `0x7ff7648c14cc` and is now `0x7ff7648c14cf`. The instruction is 3 bytes long (`6b d0 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 71, line 88: `add edx, 8`

*a little below the edge*

```text
(gdb) x/i $rip
=> 0x7ff7648c14cf <main.main_Color+63>:    add    edx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x95848d0          156780752            * rip    0x7ff7648c14d2     <main.main_Color+66>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x202              [ IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
* rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 8 = 8 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x8`. `rip` was `0x7ff7648c14cf` and is now `0x7ff7648c14d2`. The instruction is 3 bytes long (`83 c2 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 71, line 89: `mov r8d, 22`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7648c14d2 <main.main_Color+66>:    mov    r8d,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x16               22                   * rip    0x7ff7648c14d8     <main.main_Color+72>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x202              [ IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x95848d0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x95848d0` and is now `0x16`. `rip` was `0x7ff7648c14d2` and is now `0x7ff7648c14d8`. The instruction is 6 bytes long (`41 b8 16 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 71, line 90: `mov r9d, 22`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7648c14d8 <main.main_Color+72>:    mov    r9d,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x16               22                   * rip    0x7ff7648c14de     <main.main_Color+78>
  rbx 0xba37e6c          195264108            * r9  0x16               22                     eflags 0x202              [ IF ]
  rcx 0x98               152                    r10 0xff0b171f         4278916895             cs     0x33               51
  rdx 0x8                8                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x95848d0`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x95848d0` and is now `0x16`. `rip` was `0x7ff7648c14d8` and is now `0x7ff7648c14de`. The instruction is 6 bytes long (`41 b9 16 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 71, line 91: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff7648c14de <main.main_Color+78>:    call   0x7ff7649791d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x95848d0          156780752            * rip    0x7ff7648c14e3     <main.main_Color+83>
  rbx 0xba37e6c          195264108            * r9  0x95848d0          156780752              eflags 0x202              [ IF ]
* rcx 0x7ff764c4b048     140700524261448      * r10 0x960b000          157331456              cs     0x33               51
* rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x98` and is now `0x7ff764c4b048`. `rdx` was `0x8` and is now `0x95848d0`. `r8` was `0x16` and is now `0x95848d0`. `r9` was `0x16` and is now `0x95848d0`. `r10` was `0xff0b171f` and is now `0x960b000`. `rip` was `0x7ff7648c14de` and is now `0x7ff7648c14e3`. The instruction is 5 bytes long (`e8 ed 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 71, line 92: `inc r12d`

*go to the next color*

```text
(gdb) x/i $rip
=> 0x7ff7648c14e3 <main.main_Color+83>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14e6     <main.main_Color+86>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x202              [ IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff7648c14e3` and is now `0x7ff7648c14e6`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 71, line 93: `cmp r12d, 256`

*compare with their number*

```text
(gdb) x/i $rip
=> 0x7ff7648c14e6 <main.main_Color+86>:    cmp    r12d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c14ed     <main.main_Color+93>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number 256 (in hex `0x100`). Secretly it subtracts: 2 − 256 = -254. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7648c14e6` and is now `0x7ff7648c14ed`. The instruction is 7 bytes long (`41 81 fc 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 71, line 94: `jb .main_Color`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ed <main.main_Color+93>:    jb     0x7ff7648c1490 <main.main_Color>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x95848d0          156780752            * rip    0x7ff7648c1490     <main.main_Color>
  rbx 0xba37e6c          195264108              r9  0x95848d0          156780752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff764c4b048     140700524261448        r10 0x960b000          157331456              cs     0x33               51
  rdx 0x95848d0          156780752              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff0b171f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Color`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7648c14ed` and is now `0x7ff7648c1490`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+159
(gdb) continue
```

#### Step 61 of 71, line 95: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7648c14ef <main.main_Color+95>:    call   0x7ff7648c3804 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7648c14f4     <main.main_Color+10…
  rbx 0xba37e6c          195264108            * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x6ced70           7138672              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x3bc800           3917824                ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff764c4b048` and is now `0x6ced70`. `rdx` was `0x95848d0` and is now `0x0`. `r8` was `0x95848d0` and is now `0x0`. `r9` was `0x95848d0` and is now `0x0`. `r10` was `0x960b000` and is now `0x7ffd1197a720`. `r11` was `0x246` and is now `0x3bc800`. `rip` was `0x7ff7648c14ef` and is now `0x7ff7648c14f4`. The instruction is 5 bytes long (`e8 10 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 71, line 96: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7648c14f4 <main.main_Color+100>:    jmp    0x7ff7648c1484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7648c1484     <main.main_Next>
  rbx 0xba37e6c          195264108              r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6ced70           7138672                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x3bc800           3917824                ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7648c14f4` and is now `0x7ff7648c1484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 71, line 68: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff7648c1484 <main.main_Next>:    call   0x7ff7648c37c5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7648c1489     <main.main_Next+5>
  rbx 0xba37e6c          195264108              r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6ced70           7138672              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3bc800           3917824                ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff7648c1484` and is now `0x7ff7648c1489`. The instruction is 5 bytes long (`e8 3c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 71, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7648c1489 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7648c148b     <main.main_Next+7>
  rbx 0xba37e6c          195264108              r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x6ced70           7138672                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3bc800           3917824                ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7648c1489` and is now `0x7ff7648c148b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 71, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7648c148b <main.main_Next+7>:    je     0x7ff7648c14f6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7648c14f6     <main.main_Close>
  rbx 0xba37e6c          195264108              r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x6ced70           7138672                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3bc800           3917824                ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7648c148b` and is now `0x7ff7648c14f6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 71, line 98: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7648c14f6 <main.main_Close>:    call   0x7ff7648c3812 <Close_Screen>
(gdb) nexti
[Thread 26456.0x56c0 exited with code 0]
[Thread 26456.0x4bc4 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14fb     <main.main_Pop_Regi…
  rbx 0xba37e6c          195264108              r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
* rdx 0x7ff7649f4aa3     140700521810595      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6ced70` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff7649f4aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff7649f4aa3`. `r11` was `0x3bc800` and is now `0x246`. `rip` was `0x7ff7648c14f6` and is now `0x7ff7648c14fb`. The instruction is 5 bytes long (`e8 17 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 71, line 100: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7648c14fb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c14fd     <main.main_Pop_Regi…
  rbx 0xba37e6c          195264108              r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
  rdx 0x7ff7649f4aa3     140700521810595        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff764c53490    0x0000000000000001
0x5ffe60:    0x00007ffdff6b6ba7    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7648c14fb` and is now `0x7ff7648c14fd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 71, line 101: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c14fd <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1501     <main.main_Pop_Regi…
  rbx 0xba37e6c          195264108              r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
  rdx 0x7ff7649f4aa3     140700521810595        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff764c53490
0x5ffe88:    0x00007ff7648c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7649d8140    0x00000000005ffedc
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 56 = 6291064 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe78`. `rip` was `0x7ff7648c14fd` and is now `0x7ff7648c1501`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 69 of 71, line 102: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c1501 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1503     <main.main_Pop_Regi…
  rbx 0xba37e6c          195264108              r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
  rdx 0x7ff7649f4aa3     140700521810595        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff764c53490    0x00007ff7648c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7649d8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x100` and is now `0x1`. `rip` was `0x7ff7648c1501` and is now `0x7ff7648c1503`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 70 of 71, line 103: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7648c1503 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c1504     <main.main_Pop_Regi…
* rbx 0x7ff764c53490     140700524295312        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
  rdx 0x7ff7649f4aa3     140700521810595        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7648c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7649d8140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff764c53490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xba37e6c` and is now `0x7ff764c53490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7648c1503` and is now `0x7ff7648c1504`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 c5 64 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 71, line 104: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7648c1504 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7648c10c9     <__tmainCRTStartup+…
  rbx 0x7ff764c53490     140700524295312        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7649f4aa3     140700521810595        cs     0x33               51
  rdx 0x7ff7649f4aa3     140700521810595        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x698c40           6917184                es     0x2b               43
  rbp 0x7ff764c53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6987d0           6916048                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7649d8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7649db000
0x7ff7649db000 <__data_start__>:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x7ff7649db008 <__data_start__+8>:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x7ff7649db010 <File_Base+5>:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x7ff7649db018 <File_Base+13>:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x7ff7649db020 <File_Base+21>:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x7ff7649db028 <Name_Colors>:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7648c10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7648c1504` and is now `0x7ff7648c10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 8c 64 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `canvas.asm`: the source code

```nasm
;
; FILE: canvas.asm
;
; DESCRIPTION:
; Shows a wall picture, painted from its patches.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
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
  db        "Canvas", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; its name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details This picture is put together from four patches.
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
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; paint it on the canvas
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      edx, eax, 3                                         ; Y of the box
  imul      ecx, r10d, 3                                        ; X of the box
  mov       r8d, 3                                              ; load the width
  mov       r9d, 3                                              ; load the height
  call      DrawRectangle                                       ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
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

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Canvas`                 | `Canvas` is not in this file. The linker finds it in a library. |
| 18       | `extern Canvas_Height`          | `Canvas_Height` is not in this file. The linker finds it in a library. |
| 19       | `extern Canvas_Width`           | `Canvas_Width` is not in this file. The linker finds it in a library. |
| 20       | `extern Close_Screen`           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern DrawRectangle`          | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 22       | `extern Get_Wall`               | `Get_Wall` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 34       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Canvas", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 38       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 40       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `align 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 42       | `Wanted:`                       | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 43       | `dq "OSPRTA40"`                 | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 49       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                         | The function `main` begins here. What it does: Draws every point of the canvas as a box. |
| 60       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 71       | `mov rcx, [Wanted]`             | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 72       | `call Get_Wall`                 | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 73       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 75       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 76       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 77       | `xor ebx, ebx`                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Point:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 79       | `lea r10, [Canvas]`             | It works out the address of `Canvas` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov eax, [r10+rbx*4]`          | It goes to the memory at the address in `r10` plus `rbx` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 81       | `mov [rsp+32], eax`             | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 82       | `mov eax, ebx`                  | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 83       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 84       | `div dword [Canvas_Width]`      | It divides the number in `edx` and `eax` together by the number in memory at the place that is called `Canvas_Width`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 85       | `mov r10d, edx`                 | It copies the number in `edx` into `r10d`. `edx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 86       | `imul edx, eax, 3`              | It multiplies the number in `eax` by 3 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `imul ecx, r10d, 3`             | It multiplies the number in `r10d` by 3 and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `mov r8d, 3`                    | It puts the number 3 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 89       | `mov r9d, 3`                    | It puts the number 3 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 90       | `call DrawRectangle`            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 91       | `inc ebx`                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `mov eax, [Canvas_Width]`       | It goes to the memory at the place that is called `Canvas_Width`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 93       | `imul eax, [Canvas_Height]`     | It multiplies `eax` by the number in memory at the place that is called `Canvas_Height`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 94       | `cmp ebx, eax`                  | It compares the number in `ebx` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 95       | `jb .main_Point`                | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 96       | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 97       | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 100      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `canvas` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK080
PS> ..\engine\build.ps1 canvas
Built: canvas.exe
PS> gdb -q .\canvas.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff74af41450 in main ()
(gdb) x/i $rip
=> 0x7ff74af41450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 80 canvas
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af41450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff74b2d35d0     140700094903760        r8  0x6df7c0           7206848              * rip    0x7ff74af41451     <main+1>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x6d9d68           7183720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d9bf8257d34     67740092431668         cs     0x33               51
  rdx 0x6d8c10           7179280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff74b2d3490    0x00007ff74af410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff74b058100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff74b2d3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff74af41450` and is now `0x7ff74af41451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 2d 4b f7 7f 00 00`. As a number that is `0x7ff74b2d3490`.

#### Step 2 of 61, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af41451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff74b2d35d0     140700094903760        r8  0x6df7c0           7206848              * rip    0x7ff74af41453     <main+3>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x6d9d68           7183720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d9bf8257d34     67740092431668         cs     0x33               51
  rdx 0x6d8c10           7179280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff74b2d3490
0x5ffe88:    0x00007ff74af410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff74b058100    0x00000000005ffedc
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff74af41451` and is now `0x7ff74af41453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 61, line 63: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af41453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff74b2d35d0     140700094903760        r8  0x6df7c0           7206848              * rip    0x7ff74af41457     <main+7>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x6d9d68           7183720              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x3d9bf8257d34     67740092431668         cs     0x33               51
  rdx 0x6d8c10           7179280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff74af41453` and is now `0x7ff74af41457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 61, line 64: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff74af41457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff74b05b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff74b2d35d0     140700094903760        r8  0x6df7c0           7206848              * rip    0x7ff74af4145e     <main+14>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x6d9d68           7183720                eflags 0x202              [ IF ]
* rcx 0x7ff74b05b000     140700092313600        r10 0x3d9bf8257d34     67740092431668         cs     0x33               51
  rdx 0x6d8c10           7179280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74b05b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff74b05b000`. `rip` was `0x7ff74af41457` and is now `0x7ff74af4145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff74af4145e <main+14>:    call   0x7ff74af43790 <Open_Screen>
(gdb) nexti
[New Thread 23772.0x6198]
[New Thread 23772.0x63a0]
[New Thread 23772.0x67a8]
[New Thread 23772.0x214c]
[New Thread 23772.0x3374]
[New Thread 23772.0x2670]
[Thread 23772.0x214c exited with code 0]
[Thread 23772.0x3374 exited with code 0]
[Thread 23772.0x2670 exited with code 0]
[New Thread 23772.0x32b4]
[New Thread 23772.0x6324]
[New Thread 23772.0x69ac]
[New Thread 23772.0x4ea8]
[New Thread 23772.0x57e0]
[Thread 23772.0x57e0 exited with code 0]
[New Thread 23772.0x3008]
[New Thread 23772.0x6a44]
[New Thread 23772.0x41e0]
[New Thread 23772.0x6028]
[New Thread 23772.0x4cec]
[New Thread 23772.0x3288]
[New Thread 23772.0x34d8]
[New Thread 23772.0x5eac]
[New Thread 23772.0x5944]
[New Thread 23772.0x1f4c]
[New Thread 23772.0x6468]
[New Thread 23772.0x10f4]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff74af41463     <main+19>
  rbx 0x7ff74b2d3490     140700094903440      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff74b2d35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff74b05b000` and is now `0x3c`. `rdx` was `0x6d8c10` and is now `0x71c18690`. `r8` was `0x6df7c0` and is now `0xe3830d20`. `r9` was `0x6d9d68` and is now `0xbeeb8da01859f727`. `r10` was `0x3d9bf8257d34` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff74af4145e` and is now `0x7ff74af41463`. The instruction is 5 bytes long (`e8 2d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 61, line 66: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff74af41463 <main+19>:    lea    rcx,[rip+0x119b9d]        # 0x7ff74b05b007 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff74af4146a     <main+26>
  rbx 0x7ff74b2d3490     140700094903440        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x7ff74b05b007     140700092313607        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74b05b007` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff74b05b007`. `rip` was `0x7ff74af41463` and is now `0x7ff74af4146a`. The instruction is 7 bytes long (`48 8d 0d 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 67: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff74af4146a <main+26>:    call   0x7ff74af44a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af4146f     <main+31>
  rbx 0x7ff74b2d3490     140700094903440      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x15bdb461         364754017            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff74b05b007` and is now `0x15bdb461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff74af4146a` and is now `0x7ff74af4146f`. The instruction is 5 bytes long (`e8 dd 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 68: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff74af4146f <main+31>:    lea    rcx,[rip+0x119ba7]        # 0x7ff74b05b01d <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af41476     <main+38>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff74b05b01d     140700092313629        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74b05b01d` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0x15bdb461` and is now `0x7ff74b05b01d`. `rip` was `0x7ff74af4146f` and is now `0x7ff74af41476`. The instruction is 7 bytes long (`48 8d 0d a7 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 61, line 69: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff74af41476 <main+38>:    call   0x7ff74af44a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af4147b     <main+43>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x1a02e914         436398356              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff74b05b01d` and is now `0x1a02e914`. `rip` was `0x7ff74af41476` and is now `0x7ff74af4147b`. The instruction is 5 bytes long (`e8 d1 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 61, line 70: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff74af4147b <main+43>:    call   0x7ff74af43010 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af41480     <main+48>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x100              256                  * r10 0x1490b16c         345026924              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff74b150bdc     140700093320156        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1a02e914` and is now `0x100`. `r10` was `0x0` and is now `0x1490b16c`. `r11` was `0x0` and is now `0x7ff74b150bdc`. `rip` was `0x7ff74af4147b` and is now `0x7ff74af41480`. The instruction is 5 bytes long (`e8 90 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 61, line 71: `mov rcx, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x7ff74af41480 <main+48>:    mov    rcx,QWORD PTR [rip+0x119ba9]        # 0x7ff74b05b030 <Wanted>
(gdb) x/8xb 0x7ff74b05b030
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af41487     <main+55>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x303441545250534f 3473473043023549263    r10 0x1490b16c         345026924              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff74b150bdc     140700093320156        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/8xb 0x7ff74b05b030
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b05b030`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rcx`. The number is `0x303441545250534f`. Before, `rcx` held 256 (in hex `0x100`). That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x100` and is now `0x303441545250534f`. `rip` was `0x7ff74af41480` and is now `0x7ff74af41487`. The instruction is 7 bytes long (`48 8b 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b05b030` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 12 of 61, line 72: `call Get_Wall`

*paint it on the canvas*

```text
(gdb) x/i $rip
=> 0x7ff74af41487 <main+55>:    call   0x7ff74af43458 <Get_Wall>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x3                3                    * rip    0x7ff74af4148c     <main.main_Next>
  rbx 0x7ff74b2d3490     140700094903440      * r9  0x80               128                  * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff74b073d50     140700092415312        cs     0x33               51
* rdx 0x7ff74b073d50     140700092415312      * r11 0x5ffc50           6290512                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x303441545250534f` and is now `0x3`. `rdx` was `0x10000` and is now `0x7ff74b073d50`. `r8` was `0x7ffffffffffffffc` and is now `0x3`. `r9` was `0x0` and is now `0x80`. `r10` was `0x1490b16c` and is now `0x7ff74b073d50`. `r11` was `0x7ff74b150bdc` and is now `0x5ffc50`. `rip` was `0x7ff74af41487` and is now `0x7ff74af4148c`. The instruction is 5 bytes long (`e8 cc 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 61, line 74: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff74af4148c <main.main_Next>:    call   0x7ff74af437b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x5ffc90           6290576              * rip    0x7ff74af41491     <main.main_Next+5>
  rbx 0x7ff74b2d3490     140700094903440      * r9  0x7ff74b2cb098     140700094869656      * eflags 0x202              [ IF ]
* rcx 0x4100             16640                * r10 0x1                1                      cs     0x33               51
* rdx 0x411a080          68264064             * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x3` and is now `0x4100`. `rdx` was `0x7ff74b073d50` and is now `0x411a080`. `r8` was `0x3` and is now `0x5ffc90`. `r9` was `0x80` and is now `0x7ff74b2cb098`. `r10` was `0x7ff74b073d50` and is now `0x1`. `r11` was `0x5ffc50` and is now `0x5ac3750595`. `rip` was `0x7ff74af4148c` and is now `0x7ff74af41491`. The instruction is 5 bytes long (`e8 24 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 61, line 75: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff74af41491 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffc90           6290576              * rip    0x7ff74af41493     <main.main_Next+7>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x7ff74b2cb098     140700094869656        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff74af41491` and is now `0x7ff74af41493`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 61, line 76: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff74af41493 <main.main_Next+7>:    je     0x7ff74af414e5 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffc90           6290576              * rip    0x7ff74af41495     <main.main_Next+9>
  rbx 0x7ff74b2d3490     140700094903440        r9  0x7ff74b2cb098     140700094869656        eflags 0x202              [ IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff74af41493` and is now `0x7ff74af41495`. The instruction is 2 bytes long (`74 50`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 77: `xor ebx, ebx`

*begin with point 0*

```text
(gdb) x/i $rip
=> 0x7ff74af41495 <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffc90           6290576              * rip    0x7ff74af41497     <main.main_Point>
* rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656      * eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x1                1                      cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x4b2d3490`.
- **Registers:**  `rbx` was `0x7ff74b2d3490` and is now `0x0`. `rip` was `0x7ff74af41495` and is now `0x7ff74af41497`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 79: `lea r10, [Canvas]`

*load address of the canvas*

```text
(gdb) x/i $rip
=> 0x7ff74af41497 <main.main_Point>:    lea    r10,[rip+0x20fb3e]        # 0x7ff74b150fdc <Canvas>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffc90           6290576              * rip    0x7ff74af4149e     <main.main_Point+7>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                * r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74b150fdc` goes into `r10`.
- **Registers:**  `r10` was `0x1` and is now `0x7ff74b150fdc`. `rip` was `0x7ff74af41497` and is now `0x7ff74af4149e`. The instruction is 7 bytes long (`4c 8d 15 3e fb 20 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 80: `mov eax, [r10+rbx*4]`

*load the color of the point*

```text
(gdb) x/i $rip
=> 0x7ff74af4149e <main.main_Point+7>:    mov    eax,DWORD PTR [r10+rbx*4]
(gdb) x/4xb 0x7ff74b150fdc
0x7ff74b150fdc <Canvas>:    0x23    0x23    0x23    0xff
(gdb) stepi
(gdb) info registers
* rax 0xff232323         4280492835             r8  0x5ffc90           6290576              * rip    0x7ff74af414a2     <main.main_Point+11>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b150fdc
0x7ff74b150fdc <Canvas>:    0x23    0x23    0x23    0xff
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x7ff74b150fdc` and `rbx` holds `0`. It calculates `r10+rbx*4` and gets `0x7ff74b150fdc`. It copies 4 bytes from the memory at `[r10+rbx*4]` into `eax`. The number is `0xff232323` (with a sign that is -14474461). Before, `eax` held `1`. That old number is gone now. The memory at `[r10+rbx*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff232323`. `rip` was `0x7ff74af4149e` and is now `0x7ff74af414a2`. The instruction is 4 bytes long (`41 8b 04 9a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b150fdc`: `23 23 23 ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xff232323` (with a sign that is -14474461).

#### Step 19 of 61, line 81: `mov [rsp+32], eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff74af414a2 <main.main_Point+11>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0xff232323         4280492835             r8  0x5ffc90           6290576              * rip    0x7ff74af414a6     <main.main_Point+15>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x23    0x23    0x23    0xff
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xff232323` (with a sign that is -14474461). Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff74af414a2` and is now `0x7ff74af414a6`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `23 23 23 ff`. The lowest byte stands first. As a number that is `0xff232323` (with a sign that is -14474461).

#### Step 20 of 61, line 82: `mov eax, ebx`

*copy the number of the point*

```text
(gdb) x/i $rip
=> 0x7ff74af414a6 <main.main_Point+15>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414a8     <main.main_Point+17>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0x411a080          68264064               r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `0xff232323`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff232323` and is now `0x0`. `rip` was `0x7ff74af414a6` and is now `0x7ff74af414a8`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 61, line 83: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x7ff74af414a8 <main.main_Point+17>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414aa     <main.main_Point+19>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
* rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 68264064 (in hex `0x411a080`).
- **Registers:**  `rdx` was `0x411a080` and is now `0x0`. `rip` was `0x7ff74af414a8` and is now `0x7ff74af414aa`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 84: `div dword [Canvas_Width]`

*row in eax, column in edx*

```text
(gdb) x/i $rip
=> 0x7ff74af414aa <main.main_Point+19>:    div    DWORD PTR [rip+0x30fb2c]        # 0x7ff74b250fdc <Canvas_Width>
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414b0     <main.main_Point+25>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                  r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fdc`. The number to divide stands in `edx` and `eax` together. That is 0. It is divided by the memory at `[Canvas_Width]`, which is 128. Division gives two results: 0 : 128 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x7ff74af414aa` and is now `0x7ff74af414b0`. The instruction is 6 bytes long (`f7 35 2c fb 30 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fdc`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 23 of 61, line 85: `mov r10d, edx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x7ff74af414b0 <main.main_Point+25>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414b3     <main.main_Point+28>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x246              [ PF ZF IF ]
  rcx 0x4100             16640                * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `0`. Before, `r10d` held `0x4b150fdc`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ff74b150fdc` and is now `0x0`. `rip` was `0x7ff74af414b0` and is now `0x7ff74af414b3`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 61, line 86: `imul edx, eax, 3`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff74af414b3 <main.main_Point+28>:    imul   edx,eax,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414b6     <main.main_Point+31>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656      * eflags 0x206              [ PF IF ]
  rcx 0x4100             16640                  r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff74af414b3` and is now `0x7ff74af414b6`. The instruction is 3 bytes long (`6b d0 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 87: `imul ecx, r10d, 3`

*X of the box*

```text
(gdb) x/i $rip
=> 0x7ff74af414b6 <main.main_Point+31>:    imul   ecx,r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffc90           6290576              * rip    0x7ff74af414ba     <main.main_Point+35>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x4100` and is now `0x0`. `rip` was `0x7ff74af414b6` and is now `0x7ff74af414ba`. The instruction is 4 bytes long (`41 6b ca 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 88: `mov r8d, 3`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff74af414ba <main.main_Point+35>:    mov    r8d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3                3                    * rip    0x7ff74af414c0     <main.main_Point+41>
  rbx 0x0                0                      r9  0x7ff74b2cb098     140700094869656        eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x5ffc90`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffc90` and is now `0x3`. `rip` was `0x7ff74af414ba` and is now `0x7ff74af414c0`. The instruction is 6 bytes long (`41 b8 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 89: `mov r9d, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff74af414c0 <main.main_Point+41>:    mov    r9d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3                3                    * rip    0x7ff74af414c6     <main.main_Point+47>
  rbx 0x0                0                    * r9  0x3                3                      eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x4b2cb098`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ff74b2cb098` and is now `0x3`. `rip` was `0x7ff74af414c0` and is now `0x7ff74af414c6`. The instruction is 6 bytes long (`41 b9 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 61, line 90: `call DrawRectangle`

*draw the point as a box*

```text
(gdb) x/i $rip
=> 0x7ff74af414c6 <main.main_Point+47>:    call   0x7ff74aff9190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0xad1f850          181532752            * rip    0x7ff74af414cb     <main.main_Point+52>
  rbx 0x0                0                    * r9  0xad1f850          181532752            * eflags 0x202              [ IF ]
* rcx 0x7ff74b2cb048     140700094869576      * r10 0xada4db0          182078896              cs     0x33               51
* rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x0` and is now `0x7ff74b2cb048`. `rdx` was `0x0` and is now `0xad1f850`. `r8` was `0x3` and is now `0xad1f850`. `r9` was `0x3` and is now `0xad1f850`. `r10` was `0x0` and is now `0xada4db0`. `rip` was `0x7ff74af414c6` and is now `0x7ff74af414cb`. The instruction is 5 bytes long (`e8 c5 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 91: `inc ebx`

*go to the next point*

```text
(gdb) x/i $rip
=> 0x7ff74af414cb <main.main_Point+52>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xad1f850          181532752            * rip    0x7ff74af414cd     <main.main_Point+54>
* rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x202              [ IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff74af414cb` and is now `0x7ff74af414cd`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 92: `mov eax, [Canvas_Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff74af414cd <main.main_Point+54>:    mov    eax,DWORD PTR [rip+0x30fb09]        # 0x7ff74b250fdc <Canvas_Width>
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r8  0xad1f850          181532752            * rip    0x7ff74af414d3     <main.main_Point+60>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x202              [ IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fdc`. It copies 4 bytes from the memory at `[Canvas_Width]` into `eax`. The number is 128 (in hex `0x80`). Before, `eax` held `1`. That old number is gone now. The memory at `[Canvas_Width]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x80`. `rip` was `0x7ff74af414cd` and is now `0x7ff74af414d3`. The instruction is 6 bytes long (`8b 05 09 fb 30 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fdc`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 31 of 61, line 93: `imul eax, [Canvas_Height]`

*number of all points*

```text
(gdb) x/i $rip
=> 0x7ff74af414d3 <main.main_Point+60>:    imul   eax,DWORD PTR [rip+0x30fb06]        # 0x7ff74b250fe0 <Canvas_Height>
(gdb) x/4xb 0x7ff74b250fe0
0x7ff74b250fe0 <Canvas_Height>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af414da     <main.main_Point+67>
  rbx 0x1                1                      r9  0xad1f850          181532752            * eflags 0x206              [ PF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fe0
0x7ff74b250fe0 <Canvas_Height>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fe0`. It multiplies with a sign: 128 × 128 = 16384. The result goes into `eax`.
- **Registers:**  `rax` was `0x80` and is now `0x4000`. `rip` was `0x7ff74af414d3` and is now `0x7ff74af414da`. The instruction is 7 bytes long (`0f af 05 06 fb 30 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fe0`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 32 of 61, line 94: `cmp ebx, eax`

*compare with it*

```text
(gdb) x/i $rip
=> 0x7ff74af414da <main.main_Point+67>:    cmp    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af414dc     <main.main_Point+69>
  rbx 0x1                1                      r9  0xad1f850          181532752            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `cmp` compares `ebx`, which holds `1`, with `eax`, which holds 16384 (in hex `0x4000`). Secretly it subtracts: 1 − 16384 = -16383. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff74af414da` and is now `0x7ff74af414dc`. The instruction is 2 bytes long (`39 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 95: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff74af414dc <main.main_Point+69>:    jb     0x7ff74af41497 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af41497     <main.main_Point>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff74af414dc` and is now `0x7ff74af41497`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 79: `lea r10, [Canvas]`

*load address of the canvas*

```text
(gdb) x/i $rip
=> 0x7ff74af41497 <main.main_Point>:    lea    r10,[rip+0x20fb3e]        # 0x7ff74b150fdc <Canvas>
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af4149e     <main.main_Point+7>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576      * r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74b150fdc` goes into `r10`.
- **Registers:**  `r10` was `0xada4db0` and is now `0x7ff74b150fdc`. `rip` was `0x7ff74af41497` and is now `0x7ff74af4149e`. The instruction is 7 bytes long (`4c 8d 15 3e fb 20 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 61, line 80: `mov eax, [r10+rbx*4]`

*load the color of the point*

```text
(gdb) x/i $rip
=> 0x7ff74af4149e <main.main_Point+7>:    mov    eax,DWORD PTR [r10+rbx*4]
(gdb) x/4xb 0x7ff74b150fe0
0x7ff74b150fe0 <Canvas+4>:    0x27    0x27    0x27    0xff
(gdb) stepi
(gdb) info registers
* rax 0xff272727         4280756007             r8  0xad1f850          181532752            * rip    0x7ff74af414a2     <main.main_Point+11>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff232323    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b150fe0
0x7ff74b150fe0 <Canvas+4>:    0x27    0x27    0x27    0xff
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x7ff74b150fdc` and `rbx` holds `1`. It calculates `r10+rbx*4` and gets `0x7ff74b150fe0`. It copies 4 bytes from the memory at `[r10+rbx*4]` into `eax`. The number is `0xff272727` (with a sign that is -14211289). Before, `eax` held 16384 (in hex `0x4000`). That old number is gone now. The memory at `[r10+rbx*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x4000` and is now `0xff272727`. `rip` was `0x7ff74af4149e` and is now `0x7ff74af414a2`. The instruction is 4 bytes long (`41 8b 04 9a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b150fe0`: `27 27 27 ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xff272727` (with a sign that is -14211289).

#### Step 36 of 61, line 81: `mov [rsp+32], eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff74af414a2 <main.main_Point+11>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x23    0x23    0x23    0xff
(gdb) stepi
(gdb) info registers
  rax 0xff272727         4280756007             r8  0xad1f850          181532752            * rip    0x7ff74af414a6     <main.main_Point+15>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x27    0x27    0x27    0xff
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xff272727` (with a sign that is -14211289). Before, the memory at `[rsp+32]` held `0xff232323`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff74af414a2` and is now `0x7ff74af414a6`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `23 23 23 ff` and are now `27 27 27 ff`. The lowest byte stands first. As a number that is `0xff272727` (with a sign that is -14211289).

#### Step 37 of 61, line 82: `mov eax, ebx`

*copy the number of the point*

```text
(gdb) x/i $rip
=> 0x7ff74af414a6 <main.main_Point+15>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0xad1f850          181532752            * rip    0x7ff74af414a8     <main.main_Point+17>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `1`. Before, `eax` held `0xff272727`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff272727` and is now `0x1`. `rip` was `0x7ff74af414a6` and is now `0x7ff74af414a8`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 83: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x7ff74af414a8 <main.main_Point+17>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xad1f850          181532752            * rip    0x7ff74af414aa     <main.main_Point+19>
  rbx 0x1                1                      r9  0xad1f850          181532752            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
* rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 181532752 (in hex `0xad1f850`).
- **Registers:**  `rdx` was `0xad1f850` and is now `0x0`. `rip` was `0x7ff74af414a8` and is now `0x7ff74af414aa`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 61, line 84: `div dword [Canvas_Width]`

*row in eax, column in edx*

```text
(gdb) x/i $rip
=> 0x7ff74af414aa <main.main_Point+19>:    div    DWORD PTR [rip+0x30fb2c]        # 0x7ff74b250fdc <Canvas_Width>
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0xad1f850          181532752            * rip    0x7ff74af414b0     <main.main_Point+25>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x7ff74b150fdc     140700093321180        cs     0x33               51
* rdx 0x1                1                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fdc`. The number to divide stands in `edx` and `eax` together. That is 1. It is divided by the memory at `[Canvas_Width]`, which is 128. Division gives two results: 1 : 128 = 0, remainder 1. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff74af414aa` and is now `0x7ff74af414b0`. The instruction is 6 bytes long (`f7 35 2c fb 30 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fdc`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 40 of 61, line 85: `mov r10d, edx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x7ff74af414b0 <main.main_Point+25>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xad1f850          181532752            * rip    0x7ff74af414b3     <main.main_Point+28>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff74b2cb048     140700094869576      * r10 0x1                1                      cs     0x33               51
  rdx 0x1                1                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `1`. Before, `r10d` held `0x4b150fdc`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ff74b150fdc` and is now `0x1`. `rip` was `0x7ff74af414b0` and is now `0x7ff74af414b3`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 86: `imul edx, eax, 3`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff74af414b3 <main.main_Point+28>:    imul   edx,eax,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xad1f850          181532752            * rip    0x7ff74af414b6     <main.main_Point+31>
  rbx 0x1                1                      r9  0xad1f850          181532752            * eflags 0x206              [ PF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff74af414b3` and is now `0x7ff74af414b6`. The instruction is 3 bytes long (`6b d0 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 61, line 87: `imul ecx, r10d, 3`

*X of the box*

```text
(gdb) x/i $rip
=> 0x7ff74af414b6 <main.main_Point+31>:    imul   ecx,r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xad1f850          181532752            * rip    0x7ff74af414ba     <main.main_Point+35>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 1 × 3 = 3. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff74b2cb048` and is now `0x3`. `rip` was `0x7ff74af414b6` and is now `0x7ff74af414ba`. The instruction is 4 bytes long (`41 6b ca 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 88: `mov r8d, 3`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff74af414ba <main.main_Point+35>:    mov    r8d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3                3                    * rip    0x7ff74af414c0     <main.main_Point+41>
  rbx 0x1                1                      r9  0xad1f850          181532752              eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xad1f850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0xad1f850` and is now `0x3`. `rip` was `0x7ff74af414ba` and is now `0x7ff74af414c0`. The instruction is 6 bytes long (`41 b8 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 61, line 89: `mov r9d, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff74af414c0 <main.main_Point+41>:    mov    r9d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3                3                    * rip    0x7ff74af414c6     <main.main_Point+47>
  rbx 0x1                1                    * r9  0x3                3                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `r9d`. That fills 4 bytes. Before, `r9d` held `0xad1f850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0xad1f850` and is now `0x3`. `rip` was `0x7ff74af414c0` and is now `0x7ff74af414c6`. The instruction is 6 bytes long (`41 b9 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 61, line 90: `call DrawRectangle`

*draw the point as a box*

```text
(gdb) x/i $rip
=> 0x7ff74af414c6 <main.main_Point+47>:    call   0x7ff74aff9190 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0xad1f850          181532752            * rip    0x7ff74af414cb     <main.main_Point+52>
  rbx 0x1                1                    * r9  0xad1f850          181532752            * eflags 0x202              [ IF ]
* rcx 0x7ff74b2cb048     140700094869576      * r10 0xada4db0          182078896              cs     0x33               51
* rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x7ff74b2cb048`. `rdx` was `0x0` and is now `0xad1f850`. `r8` was `0x3` and is now `0xad1f850`. `r9` was `0x3` and is now `0xad1f850`. `r10` was `0x1` and is now `0xada4db0`. `rip` was `0x7ff74af414c6` and is now `0x7ff74af414cb`. The instruction is 5 bytes long (`e8 c5 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 61, line 91: `inc ebx`

*go to the next point*

```text
(gdb) x/i $rip
=> 0x7ff74af414cb <main.main_Point+52>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xad1f850          181532752            * rip    0x7ff74af414cd     <main.main_Point+54>
* rbx 0x2                2                      r9  0xad1f850          181532752              eflags 0x202              [ IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff74af414cb` and is now `0x7ff74af414cd`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 61, line 92: `mov eax, [Canvas_Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff74af414cd <main.main_Point+54>:    mov    eax,DWORD PTR [rip+0x30fb09]        # 0x7ff74b250fdc <Canvas_Width>
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r8  0xad1f850          181532752            * rip    0x7ff74af414d3     <main.main_Point+60>
  rbx 0x2                2                      r9  0xad1f850          181532752              eflags 0x202              [ IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fdc
0x7ff74b250fdc <Canvas_Width>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fdc`. It copies 4 bytes from the memory at `[Canvas_Width]` into `eax`. The number is 128 (in hex `0x80`). Before, `eax` held `1`. That old number is gone now. The memory at `[Canvas_Width]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x80`. `rip` was `0x7ff74af414cd` and is now `0x7ff74af414d3`. The instruction is 6 bytes long (`8b 05 09 fb 30 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fdc`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 48 of 61, line 93: `imul eax, [Canvas_Height]`

*number of all points*

```text
(gdb) x/i $rip
=> 0x7ff74af414d3 <main.main_Point+60>:    imul   eax,DWORD PTR [rip+0x30fb06]        # 0x7ff74b250fe0 <Canvas_Height>
(gdb) x/4xb 0x7ff74b250fe0
0x7ff74b250fe0 <Canvas_Height>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af414da     <main.main_Point+67>
  rbx 0x2                2                      r9  0xad1f850          181532752            * eflags 0x206              [ PF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff74b250fe0
0x7ff74b250fe0 <Canvas_Height>:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74b250fe0`. It multiplies with a sign: 128 × 128 = 16384. The result goes into `eax`.
- **Registers:**  `rax` was `0x80` and is now `0x4000`. `rip` was `0x7ff74af414d3` and is now `0x7ff74af414da`. The instruction is 7 bytes long (`0f af 05 06 fb 30 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74b250fe0`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 49 of 61, line 94: `cmp ebx, eax`

*compare with it*

```text
(gdb) x/i $rip
=> 0x7ff74af414da <main.main_Point+67>:    cmp    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af414dc     <main.main_Point+69>
  rbx 0x2                2                      r9  0xad1f850          181532752            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `cmp` compares `ebx`, which holds `2`, with `eax`, which holds 16384 (in hex `0x4000`). Secretly it subtracts: 2 − 16384 = -16382. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff74af414da` and is now `0x7ff74af414dc`. The instruction is 2 bytes long (`39 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 95: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff74af414dc <main.main_Point+69>:    jb     0x7ff74af41497 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r8  0xad1f850          181532752            * rip    0x7ff74af41497     <main.main_Point>
  rbx 0x2                2                      r9  0xad1f850          181532752              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff74b2cb048     140700094869576        r10 0xada4db0          182078896              cs     0x33               51
  rdx 0xad1f850          181532752              r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff272727    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff74af414dc` and is now `0x7ff74af41497`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+142
(gdb) continue
```

#### Step 51 of 61, line 96: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff74af414de <main.main_Point+71>:    call   0x7ff74af437f4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff74af414e3     <main.main_Point+76>
  rbx 0x4000             16384                  r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7143b0           7422896              * r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                    * r11 0x2b8800           2852864                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4000` and is now `0x1`. `rcx` was `0x7` and is now `0x7143b0`. `r8` was `0xad23510` and is now `0x0`. `r10` was `0x0` and is now `0xc1f0`. `r11` was `0xc000` and is now `0x2b8800`. `rip` was `0x7ff74af414de` and is now `0x7ff74af414e3`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff74af414e3 <main.main_Point+76>:    jmp    0x7ff74af4148c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff74af4148c     <main.main_Next>
  rbx 0x4000             16384                  r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7143b0           7422896                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x2b8800           2852864                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff74af414e3` and is now `0x7ff74af4148c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 61, line 74: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff74af4148c <main.main_Next>:    call   0x7ff74af437b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74af41491     <main.main_Next+5>
  rbx 0x4000             16384                  r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7143b0           7422896              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b8800           2852864                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff74af4148c` and is now `0x7ff74af41491`. The instruction is 5 bytes long (`e8 24 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 61, line 75: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff74af41491 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74af41493     <main.main_Next+7>
  rbx 0x4000             16384                  r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7143b0           7422896                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b8800           2852864                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff74af41491` and is now `0x7ff74af41493`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 76: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff74af41493 <main.main_Next+7>:    je     0x7ff74af414e5 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74af414e5     <main.main_Close>
  rbx 0x4000             16384                  r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7143b0           7422896                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b8800           2852864                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff74af41493` and is now `0x7ff74af414e5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 61, line 99: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff74af414e5 <main.main_Close>:    call   0x7ff74af43802 <Close_Screen>
(gdb) nexti
[Thread 23772.0x10f4 exited with code 0]
[Thread 23772.0x3008 exited with code 0]
[Thread 23772.0x6a44 exited with code 0]
[Thread 23772.0x41e0 exited with code 0]
[Thread 23772.0x6028 exited with code 0]
[Thread 23772.0x34d8 exited with code 0]
[Thread 23772.0x4cec exited with code 0]
[Thread 23772.0x3288 exited with code 0]
[Thread 23772.0x5944 exited with code 0]
[Thread 23772.0x5eac exited with code 0]
[Thread 23772.0x1f4c exited with code 0]
[Thread 23772.0x6468 exited with code 0]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af414ea     <main.main_Pop_Regi…
  rbx 0x4000             16384                  r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
* rdx 0x7ff74b074aa3     140700092418723      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7143b0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff74b074aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff74b074aa3`. `r11` was `0x2b8800` and is now `0x246`. `rip` was `0x7ff74af414e5` and is now `0x7ff74af414ea`. The instruction is 5 bytes long (`e8 18 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 61, line 101: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff74af414ea <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af414ec     <main.main_Pop_Regi…
  rbx 0x4000             16384                  r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
  rdx 0x7ff74b074aa3     140700092418723        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff74b2d3490    0x0000000000000001
0x5ffe60:    0x00007ffdff070f17    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff74af414ea` and is now `0x7ff74af414ec`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 61, line 102: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af414ec <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af414f0     <main.main_Pop_Regi…
  rbx 0x4000             16384                  r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
  rdx 0x7ff74b074aa3     140700092418723        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff74b2d3490
0x5ffe88:    0x00007ff74af410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff74b058100    0x00000000005ffedc
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 56 = 6291064 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe78`. `rip` was `0x7ff74af414ec` and is now `0x7ff74af414f0`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 59 of 61, line 103: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af414f0 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af414f2     <main.main_Pop_Regi…
  rbx 0x4000             16384                  r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
  rdx 0x7ff74b074aa3     140700092418723        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff74b2d3490    0x00007ff74af410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff74b058100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `rip` was `0x7ff74af414f0` and is now `0x7ff74af414f2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 61, line 104: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff74af414f2 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af414f3     <main.main_Pop_Regi…
* rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
  rdx 0x7ff74b074aa3     140700092418723        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff74af410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff74b058100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff74b2d3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4000` and is now `0x7ff74b2d3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff74af414f2` and is now `0x7ff74af414f3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 2d 4b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 61, line 105: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff74af414f3 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74af410c9     <__tmainCRTStartup+…
  rbx 0x7ff74b2d3490     140700094903440        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74b074aa3     140700092418723        cs     0x33               51
  rdx 0x7ff74b074aa3     140700092418723        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6d8c10           7179280                es     0x2b               43
  rbp 0x7ff74b2d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d87a0           7178144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff74b058100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/56xb 0x7ff74b05b000
0x7ff74b05b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff74b05b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff74b05b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff74b05b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff74b05b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff74b05b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff74b05b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff74af410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff74af414f3` and is now `0x7ff74af410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 f4 4a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `missing.asm`: the source code

```nasm
;
; FILE: missing.asm
;
; DESCRIPTION:
; Shows what happens if a picture is missing.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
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
  db        "Canvas", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "NOTTHERE"                                          ; no picture has this name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details Red and black boxes shout: here is a mistake!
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
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; paint it on the canvas
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      edx, eax, 6                                         ; Y of the box
  imul      ecx, r10d, 6                                        ; X of the box
  mov       r8d, 6                                              ; load the width
  mov       r9d, 6                                              ; load the height
  call      DrawRectangle                                       ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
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

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Canvas`                 | `Canvas` is not in this file. The linker finds it in a library. |
| 18       | `extern Canvas_Height`          | `Canvas_Height` is not in this file. The linker finds it in a library. |
| 19       | `extern Canvas_Width`           | `Canvas_Width` is not in this file. The linker finds it in a library. |
| 20       | `extern Close_Screen`           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern DrawRectangle`          | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 22       | `extern Get_Wall`               | `Get_Wall` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 34       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Canvas", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 38       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 40       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `align 8`                       | It leaves bytes empty until the address is divisible by 8.   |
| 42       | `Wanted:`                       | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 43       | `dq "NOTTHERE"`                 | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 49       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                         | The function `main` begins here. What it does: Draws every point of the canvas as a box. |
| 60       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 71       | `mov rcx, [Wanted]`             | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 72       | `call Get_Wall`                 | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 73       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 75       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 76       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 77       | `xor ebx, ebx`                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Point:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 79       | `lea r10, [Canvas]`             | It works out the address of `Canvas` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov eax, [r10+rbx*4]`          | It goes to the memory at the address in `r10` plus `rbx` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 81       | `mov [rsp+32], eax`             | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 82       | `mov eax, ebx`                  | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 83       | `xor edx, edx`                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 84       | `div dword [Canvas_Width]`      | It divides the number in `edx` and `eax` together by the number in memory at the place that is called `Canvas_Width`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 85       | `mov r10d, edx`                 | It copies the number in `edx` into `r10d`. `edx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 86       | `imul edx, eax, 6`              | It multiplies the number in `eax` by 6 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `imul ecx, r10d, 6`             | It multiplies the number in `r10d` by 6 and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `mov r8d, 6`                    | It puts the number 6 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 89       | `mov r9d, 6`                    | It puts the number 6 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 90       | `call DrawRectangle`            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 91       | `inc ebx`                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `mov eax, [Canvas_Width]`       | It goes to the memory at the place that is called `Canvas_Width`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 93       | `imul eax, [Canvas_Height]`     | It multiplies `eax` by the number in memory at the place that is called `Canvas_Height`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 94       | `cmp ebx, eax`                  | It compares the number in `ebx` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 95       | `jb .main_Point`                | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 96       | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 97       | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 100      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `missing` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK080
PS> ..\engine\build.ps1 missing
Built: missing.exe
PS> gdb -q .\missing.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff67bb71450 in main ()
(gdb) x/i $rip
=> 0x7ff67bb71450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 80 missing
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff67bb71450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff67bf035d0     140696618022352        r8  0x6bf7c0           7075776              * rip    0x7ff67bb71451     <main+1>
  rbx 0x7ff67bf03490     140696618022032        r9  0x6b9d68           7052648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7fda9699f8f0     140576806271216        cs     0x33               51
  rdx 0x6b8c10           7048208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff67bf03490    0x00007ff67bb710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff67bc88100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff67bf03490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff67bb71450` and is now `0x7ff67bb71451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 f0 7b f6 7f 00 00`. As a number that is `0x7ff67bf03490`.

#### Step 2 of 61, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff67bb71451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff67bf035d0     140696618022352        r8  0x6bf7c0           7075776              * rip    0x7ff67bb71453     <main+3>
  rbx 0x7ff67bf03490     140696618022032        r9  0x6b9d68           7052648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7fda9699f8f0     140576806271216        cs     0x33               51
  rdx 0x6b8c10           7048208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff67bf03490
0x5ffe88:    0x00007ff67bb710c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff67bc88100    0x00000000005ffedc
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff67bb71451` and is now `0x7ff67bb71453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 61, line 63: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff67bb71453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff67bf035d0     140696618022352        r8  0x6bf7c0           7075776              * rip    0x7ff67bb71457     <main+7>
  rbx 0x7ff67bf03490     140696618022032        r9  0x6b9d68           7052648              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x7fda9699f8f0     140576806271216        cs     0x33               51
  rdx 0x6b8c10           7048208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff67bb71453` and is now `0x7ff67bb71457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 61, line 64: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff67bb71457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff67bc8b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff67bf035d0     140696618022352        r8  0x6bf7c0           7075776              * rip    0x7ff67bb7145e     <main+14>
  rbx 0x7ff67bf03490     140696618022032        r9  0x6b9d68           7052648                eflags 0x202              [ IF ]
* rcx 0x7ff67bc8b000     140696615432192        r10 0x7fda9699f8f0     140576806271216        cs     0x33               51
  rdx 0x6b8c10           7048208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff67bc8b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff67bc8b000`. `rip` was `0x7ff67bb71457` and is now `0x7ff67bb7145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff67bb7145e <main+14>:    call   0x7ff67bb73790 <Open_Screen>
(gdb) nexti
[New Thread 3684.0x68c4]
[New Thread 3684.0x3be4]
[New Thread 3684.0x1050]
[New Thread 3684.0x3148]
[Thread 3684.0x3148 exited with code 0]
[New Thread 3684.0x309c]
[New Thread 3684.0x3da8]
[New Thread 3684.0x6864]
[New Thread 3684.0xac0]
[Thread 3684.0xac0 exited with code 0]
[Thread 3684.0x309c exited with code 1]
[New Thread 3684.0x4960]
[New Thread 3684.0x2850]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff67bb71463     <main+19>
  rbx 0x7ff67bf03490     140696618022032      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff67bf035d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff67bc8b000` and is now `0x3c`. `rdx` was `0x6b8c10` and is now `0x71c18690`. `r8` was `0x6bf7c0` and is now `0xe3830d20`. `r9` was `0x6b9d68` and is now `0xbeeb8da01859f727`. `r10` was `0x7fda9699f8f0` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff67bb7145e` and is now `0x7ff67bb71463`. The instruction is 5 bytes long (`e8 2d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 61, line 66: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff67bb71463 <main+19>:    lea    rcx,[rip+0x119b9d]        # 0x7ff67bc8b007 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff67bb7146a     <main+26>
  rbx 0x7ff67bf03490     140696618022032        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x7ff67bc8b007     140696615432199        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff67bc8b007` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff67bc8b007`. `rip` was `0x7ff67bb71463` and is now `0x7ff67bb7146a`. The instruction is 7 bytes long (`48 8d 0d 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 67: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff67bb7146a <main+26>:    call   0x7ff67bb74a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67bb7146f     <main+31>
  rbx 0x7ff67bf03490     140696618022032      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0xcd09461          214996065            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff67bc8b007` and is now `0xcd09461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff67bb7146a` and is now `0x7ff67bb7146f`. The instruction is 5 bytes long (`e8 dd 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 68: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff67bb7146f <main+31>:    lea    rcx,[rip+0x119ba7]        # 0x7ff67bc8b01d <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67bb71476     <main+38>
  rbx 0x7ff67bf03490     140696618022032        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff67bc8b01d     140696615432221        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x6b8c10           7048208                es     0x2b               43
  rbp 0x7ff67bf03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x6b87a0           7047072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000030    0x00007ffd15f29327
0x5ffe50:    0x00007ff67bf03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/56xb 0x7ff67bc8b000
0x7ff67bc8b000 <__data_start__>:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x7ff67bc8b008 <File_Base+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x7ff67bc8b010 <File_Base+9>:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x7ff67bc8b018 <File_Base+17>:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x7ff67bc8b020 <File_Pictures+3>:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x7ff67bc8b028 <File_Pictures+11>:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x7ff67bc8b030 <Wanted>:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff67bc8b01d` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd09461` and is now `0x7ff67bc8b01d`. `rip` was `0x7ff67bb7146f` and is now `0x7ff67bb71476`. The instruction is 7 bytes long (`48 8d 0d a7 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 8 of the 61 steps of `missing`.** You find all of them in the extra book [56-textures.pdf](../textbook/steps/56-textures.pdf).

---

## More Programs

The extra book [56-textures.pdf](../textbook/steps/56-textures.pdf) shows the steps of the other programs of this chapter, too: `broken` (61), `fixed` (61), `floor` (61), `ghost` (117), `gray` (92), `pattern` (79), `sprite` (61).

[Back to Week 80](WEEK080.md)
