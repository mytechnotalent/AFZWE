# Week 83a: Every Line and Every Step in GDB

This is the second notebook of [Week 83](WEEK083.md), *Floors and Ceilings: Convex Shapes and the Tree of Cuts*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `pieces.asm`: the source code

```nasm
;
; FILE: pieces.asm
;
; DESCRIPTION:
; Shows the pieces of the map, each in its own color.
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
extern Find_Leaf                                                ; finds the piece at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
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
  db        "Pieces", 0                                         ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Units:
  dd        2.8                                                 ; units of the map for one pixel
Left_Units:
  dd        -110.0                                              ; the window begins here, X
Top_Units:
  dd        1080.0                                              ; the window begins here, Y

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for each box of the window in which piece it is.
;
; @details The number of the piece is mixed into a color.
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
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin at the top
.main_Row:
  xor       ebx, ebx                                            ; begin at the left edge
.main_Box:
  cvtsi2ss  xmm0, ebx                                           ; load X of the box
  mulss     xmm0, [Units]                                       ; as units of the map
  addss     xmm0, [Left_Units]                                  ; from the left edge
  cvtsi2ss  xmm2, r12d                                          ; load Y of the box
  mulss     xmm2, [Units]                                       ; as units of the map
  movss     xmm1, [Top_Units]                                   ; load the upper edge
  subss     xmm1, xmm2                                          ; the map counts up
  call      Find_Leaf                                           ; which piece is there?
  imul      eax, eax, 0x3D4C5B                                  ; mix the number into a color
  and       eax, 0x00FFFFFF                                     ; only red, green and blue
  or        eax, 0xFF303030                                     ; not clear and not too dark
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  call      DrawRectangle                                       ; draw the box
  add       ebx, 4                                              ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Box                                           ; repeat for the whole row
  add       r12d, 4                                             ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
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

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`    | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`           | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`      | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`     | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Find_Leaf`         | `Find_Leaf` is not in this file. The linker finds it in another file. |
| 20       | `extern Load_Map`          | `Load_Map` is not in this file. The linker finds it in another file. |
| 21       | `extern Make_Floors`       | `Make_Floors` is not in this file. The linker finds it in another file. |
| 22       | `extern Next_Picture`      | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`       | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Show_Picture`      | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 32       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 33       | `Title:`                   | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 34       | `db "Pieces", 0`           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `File_Map:`                | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 36       | `db "../wads/book.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `Name_Of_Map:`             | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 38       | `db "MAP01", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `Units:`                   | A name for the memory that follows. In the code, `Units` is the address of its first byte, and `[Units]` is what lies there. |
| 40       | `dd 2.8`                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `Left_Units:`              | A name for the memory that follows. In the code, `Left_Units` is the address of its first byte, and `[Left_Units]` is what lies there. |
| 42       | `dd -110.0`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `Top_Units:`               | A name for the memory that follows. In the code, `Top_Units` is the address of its first byte, and `[Top_Units]` is what lies there. |
| 44       | `dd 1080.0`                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 50       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                    | The function `main` begins here. What it does: Asks for each box of the window in which piece it is. |
| 61       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `push r12`                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `sub rsp, 56`              | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 65       | `lea rcx, [Title]`         | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call Open_Screen`         | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 67       | `lea rcx, [File_Map]`      | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call Add_Wad`             | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 69       | `lea rcx, [Name_Of_Map]`   | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call Load_Map`            | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 71       | `call Make_Floors`         | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 72       | `test eax, eax`            | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 73       | `jz .main_Close`           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 74       | `.main_Next:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 75       | `call Next_Picture`        | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 76       | `test eax, eax`            | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 77       | `jz .main_Close`           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 78       | `xor r12d, r12d`           | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 79       | `.main_Row:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 80       | `xor ebx, ebx`             | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 81       | `.main_Box:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Box`. |
| 82       | `cvtsi2ss xmm0, ebx`       | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm0`. No flag changes. |
| 83       | `mulss xmm0, [Units]`      | It multiplies `xmm0` by the number in memory at the place that is called `Units`. These are floats. The result stays in `xmm0`. No flag changes. |
| 84       | `addss xmm0, [Left_Units]` | It adds the number in memory at the place that is called `Left_Units` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 85       | `cvtsi2ss xmm2, r12d`      | It makes a float from the whole number: it takes the number in `r12d` and puts the result into `xmm2`. No flag changes. |
| 86       | `mulss xmm2, [Units]`      | It multiplies `xmm2` by the number in memory at the place that is called `Units`. These are floats. The result stays in `xmm2`. No flag changes. |
| 87       | `movss xmm1, [Top_Units]`  | It reads a float (4 bytes) from the memory at the place that is called `Top_Units` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 88       | `subss xmm1, xmm2`         | It subtracts the number in `xmm2` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 89       | `call Find_Leaf`           | It calls the function `Find_Leaf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Leaf`. When `Find_Leaf` is done, its `ret` comes back to the next line. What `Find_Leaf` does: Finds the piece at a place. |
| 90       | `imul eax, eax, 0x3D4C5B`  | It multiplies the number in `eax` by `0x3D4C5B` (4017243) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 91       | `and eax, 0x00FFFFFF`      | It keeps the bits of `eax` where the number `0x00FFFFFF` (16777215) also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 92       | `or eax, 0xFF303030`       | It sets every bit of `eax` to 1 where the number `0xFF303030` (4281348144) has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 93       | `mov [rsp+32], eax`        | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 94       | `mov ecx, ebx`             | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 95       | `mov edx, r12d`            | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 96       | `mov r8d, 4`               | It puts the number 4 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 97       | `mov r9d, 4`               | It puts the number 4 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 98       | `call DrawRectangle`       | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 99       | `add ebx, 4`               | It adds the number 4 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 100      | `cmp ebx, WIDTH`           | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 101      | `jb .main_Box`             | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Box`. If no, it simply goes on with the next line. |
| 102      | `add r12d, 4`              | It adds the number 4 to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 103      | `cmp r12d, HEIGHT`         | It compares the number in `r12d` (4 bytes) with the number `HEIGHT` (that is 400). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 104      | `jb .main_Row`             | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 105      | `call Show_Picture`        | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 106      | `jmp .main_Next`           | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 107      | `.main_Close:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 108      | `call Close_Screen`        | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 109      | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 110      | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 111      | `add rsp, 56`              | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 112      | `pop r12`                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 113      | `pop rbx`                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `pieces` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK083
PS> ..\engine\build.ps1 pieces
Built: pieces.exe
PS> gdb -q .\pieces.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff77a411450 in main ()
(gdb) x/i $rip
=> 0x7ff77a411450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 83 pieces
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 72, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a411450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff77a7a35d0     140700888479184        r8  0x75f870           7731312              * rip    0x7ff77a411451     <main+1>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x759da8           7708072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd106a37da2b1     229826442928817        cs     0x33               51
  rdx 0x758c50           7703632                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff77a7a3490    0x00007ff77a4110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff77a528140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff77a7a3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff77a411450` and is now `0x7ff77a411451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 7a 7a f7 7f 00 00`. As a number that is `0x7ff77a7a3490`.

#### Step 2 of 72, line 63: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a411451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff77a7a35d0     140700888479184        r8  0x75f870           7731312              * rip    0x7ff77a411453     <main+3>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x759da8           7708072                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd106a37da2b1     229826442928817        cs     0x33               51
  rdx 0x758c50           7703632                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff77a7a3490
0x5ffe88:    0x00007ff77a4110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff77a528140    0x00000000005ffedc
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff77a411451` and is now `0x7ff77a411453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 72, line 64: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a411453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff77a7a35d0     140700888479184        r8  0x75f870           7731312              * rip    0x7ff77a411457     <main+7>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x759da8           7708072              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd106a37da2b1     229826442928817        cs     0x33               51
  rdx 0x758c50           7703632                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff77a411453` and is now `0x7ff77a411457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 72, line 65: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff77a411457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff77a52b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff77a7a35d0     140700888479184        r8  0x75f870           7731312              * rip    0x7ff77a41145e     <main+14>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x759da8           7708072                eflags 0x202              [ IF ]
* rcx 0x7ff77a52b000     140700885889024        r10 0xd106a37da2b1     229826442928817        cs     0x33               51
  rdx 0x758c50           7703632                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff77a52b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff77a52b000`. `rip` was `0x7ff77a411457` and is now `0x7ff77a41145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 72, line 66: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff77a41145e <main+14>:    call   0x7ff77a4137c0 <Open_Screen>
(gdb) nexti
[New Thread 24120.0x4c44]
[New Thread 24120.0x6ab8]
[New Thread 24120.0x22e4]
[New Thread 24120.0x600c]
[Thread 24120.0x600c exited with code 0]
[New Thread 24120.0x430c]
[New Thread 24120.0x58ac]
[New Thread 24120.0x6824]
[New Thread 24120.0x2308]
[Thread 24120.0x2308 exited with code 0]
[Thread 24120.0x430c exited with code 1]
[New Thread 24120.0x3780]
[New Thread 24120.0x5e10]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff77a411463     <main+19>
  rbx 0x7ff77a7a3490     140700888478864      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v8_half = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v4_float = {0x380035, 0x66002d, 0x6f006c, 0x72006f}, v2_double = {0x66002d00380035, 0x72006f006f006c}, v16_int8 = {0x35, 0x0, 0x38, 0x0, 0x2d, 0x0, 0x66, 0x0, 0x6c, 0x0, 0x6f, 0x0, 0x6f, 0x0, 0x72, 0x0}, v8_int16 = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v4_int32 = {0x380035, 0x66002d, 0x6f006c, 0x72006f}, v2_int64 = {0x66002d00380035, 0x72006f006f006c}, uint128 = 0x72006f006f006c0066002d00380035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff77a7a35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff77a52b000` and is now `0x3c`. `rdx` was `0x758c50` and is now `0x71c18690`. `r8` was `0x75f870` and is now `0xe3830d20`. `r9` was `0x759da8` and is now `0xbeeb8da01859f727`. `r10` was `0xd106a37da2b1` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff77a41145e` and is now `0x7ff77a411463`. The instruction is 5 bytes long (`e8 5d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 72, line 67: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff77a411463 <main+19>:    lea    rcx,[rip+0x119b9d]        # 0x7ff77a52b007 <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff77a41146a     <main+26>
  rbx 0x7ff77a7a3490     140700888478864        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x7ff77a52b007     140700885889031        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff77a52b007` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff77a52b007`. `rip` was `0x7ff77a411463` and is now `0x7ff77a41146a`. The instruction is 7 bytes long (`48 8d 0d 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 72, line 68: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff77a41146a <main+26>:    call   0x7ff77a414a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41146f     <main+31>
  rbx 0x7ff77a7a3490     140700888478864      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x959d338          156881720            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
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

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff77a52b007` and is now `0x959d338`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x5000000000000000`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff77a41146a` and is now `0x7ff77a41146f`. The instruction is 5 bytes long (`e8 0d 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 72, line 69: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff77a41146f <main+31>:    lea    rcx,[rip+0x119ba2]        # 0x7ff77a52b018 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411476     <main+38>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff77a52b018     140700885889048        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff77a52b018` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x959d338` and is now `0x7ff77a52b018`. `rip` was `0x7ff77a41146f` and is now `0x7ff77a411476`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 72, line 70: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff77a411476 <main+38>:    call   0x7ff77a412f9b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41147b     <main+43>
  rbx 0x7ff77a7a3490     140700888478864      * r9  0x750070           7667824                eflags 0x206              [ PF IF ]
* rcx 0x959b574          156874100            * r10 0x1                1                      cs     0x33               51
* rdx 0x95ab2e0          156938976            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff77a52b018` and is now `0x959b574`. `rdx` was `0x10000` and is now `0x95ab2e0`. `r9` was `0x0` and is now `0x750070`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff77a411476` and is now `0x7ff77a41147b`. The instruction is 5 bytes long (`e8 20 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 72, line 71: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff77a41147b <main+43>:    call   0x7ff77a4124c0 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411480     <main+48>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x750070           7667824                eflags 0x206              [ PF IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6a0           6289056              * r11 0x7ff77a5a0e98     140700886371992        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x443c0000, 0x0, 0x0, 0x0}, v2_double = {0x443c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x443c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x443c0000, 0x0}, uint128 = 0x443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x959b574` and is now `0x84`. `rdx` was `0x95ab2e0` and is now `0x5ff6a0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff77a5a0e98`. `rip` was `0x7ff77a41147b` and is now `0x7ff77a411480`. The instruction is 5 bytes long (`e8 40 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 72, line 72: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff77a411480 <main+48>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411482     <main+50>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x750070           7667824              * eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6a0           6289056                r11 0x7ff77a5a0e98     140700886371992        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff77a411480` and is now `0x7ff77a411482`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 72, line 73: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff77a411482 <main+50>:    je     0x7ff77a411518 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411488     <main.main_Next>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x750070           7667824                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6a0           6289056                r11 0x7ff77a5a0e98     140700886371992        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff77a411482` and is now `0x7ff77a411488`. The instruction is 6 bytes long (`0f 84 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 72, line 75: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff77a411488 <main.main_Next>:    call   0x7ff77a4137e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41148d     <main.main_Next+5>
  rbx 0x7ff77a7a3490     140700888478864      * r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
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
- **Registers:**  `rcx` was `0x84` and is now `0x5ffdb0`. `rdx` was `0x5ff6a0` and is now `0x0`. `r9` was `0x750070` and is now `0x10000`. `r10` was `0x44200000443c0000` and is now `0x0`. `r11` was `0x7ff77a5a0e98` and is now `0x246`. `rip` was `0x7ff77a411488` and is now `0x7ff77a41148d`. The instruction is 5 bytes long (`e8 58 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 72, line 76: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff77a41148d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41148f     <main.main_Next+7>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff77a41148d` and is now `0x7ff77a41148f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 72, line 77: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff77a41148f <main.main_Next+7>:    je     0x7ff77a411518 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411495     <main.main_Next+13>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff77a41148f` and is now `0x7ff77a411495`. The instruction is 6 bytes long (`0f 84 83 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 72, line 78: `xor r12d, r12d`

*begin at the top*

```text
(gdb) x/i $rip
=> 0x7ff77a411495 <main.main_Next+13>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411498     <main.main_Row>
  rbx 0x7ff77a7a3490     140700888478864        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `1`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff77a411495` and is now `0x7ff77a411498`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 72, line 80: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x7ff77a411498 <main.main_Row>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41149a     <main.main_Box>
* rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x7a7a3490`.
- **Registers:**  `rbx` was `0x7ff77a7a3490` and is now `0x0`. `rip` was `0x7ff77a411498` and is now `0x7ff77a41149a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 72, line 82: `cvtsi2ss xmm0, ebx`

*load X of the box*

```text
(gdb) x/i $rip
=> 0x7ff77a41149a <main.main_Box>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41149e     <main.main_Box+4>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff77a41149a` and is now `0x7ff77a41149e`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 72, line 83: `mulss xmm0, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x7ff77a41149e <main.main_Box+4>:    mulss  xmm0,DWORD PTR [rip+0x119b78]        # 0x7ff77a52b01e <Units>
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114a6     <main.main_Box+12>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b01e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a41149e` and is now `0x7ff77a4114a6`. The instruction is 8 bytes long (`f3 0f 59 05 78 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b01e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 20 of 72, line 84: `addss xmm0, [Left_Units]`

*from the left edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114a6 <main.main_Box+12>:    addss  xmm0,DWORD PTR [rip+0x119b74]        # 0x7ff77a52b022 <Left_Units>
(gdb) x/4xb 0x7ff77a52b022
0x7ff77a52b022 <Left_Units>:    0x00    0x00    0xdc    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114ae     <main.main_Box+20>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b022
0x7ff77a52b022 <Left_Units>:    0x00    0x00    0xdc    0xc2
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2dc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2dc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2dc0000, 0x0, 0x0, 0x0}, v2_double = {0xc2dc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xdc, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2dc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2dc0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2dc0000, 0x0}, uint128 = 0xc2dc0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b022`. That is the place that we call `Left_Units`. It calculates with the lowest float of each register: 0 + -110 = -110. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114a6` and is now `0x7ff77a4114ae`. The instruction is 8 bytes long (`f3 0f 58 05 74 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b022` (`Left_Units`): `00 00 dc c2`. The lowest byte stands first. Reading does not change them. As a float that is -110.

#### Step 21 of 72, line 85: `cvtsi2ss xmm2, r12d`

*load Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff77a4114ae <main.main_Box+20>:    cvtsi2ss xmm2,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114b3     <main.main_Box+25>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff77a4114ae` and is now `0x7ff77a4114b3`. The instruction is 5 bytes long (`f3 41 0f 2a d4`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 72, line 86: `mulss xmm2, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x7ff77a4114b3 <main.main_Box+25>:    mulss  xmm2,DWORD PTR [rip+0x119b63]        # 0x7ff77a52b01e <Units>
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114bb     <main.main_Box+33>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b01e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114b3` and is now `0x7ff77a4114bb`. The instruction is 8 bytes long (`f3 0f 59 15 63 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b01e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 23 of 72, line 87: `movss xmm1, [Top_Units]`

*load the upper edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114bb <main.main_Box+33>:    movss  xmm1,DWORD PTR [rip+0x119b63]        # 0x7ff77a52b026 <Top_Units>
(gdb) x/4xb 0x7ff77a52b026
0x7ff77a52b026 <Top_Units>:    0x00    0x00    0x87    0x44
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114c3     <main.main_Box+41>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b026
0x7ff77a52b026 <Top_Units>:    0x00    0x00    0x87    0x44
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b026`. That is the place that we call `Top_Units`. It copies one float, 4 bytes, from the memory at `[Top_Units]` into `xmm1`. The number is 1080. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff77a4114bb` and is now `0x7ff77a4114c3`. The instruction is 8 bytes long (`f3 0f 10 0d 63 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b026` (`Top_Units`): `00 00 87 44`. The lowest byte stands first. Reading does not change them. As a float that is 1080.

#### Step 24 of 72, line 88: `subss xmm1, xmm2`

*the map counts up*

```text
(gdb) x/i $rip
=> 0x7ff77a4114c3 <main.main_Box+41>:    subss  xmm1,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114c7     <main.main_Box+45>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 1080 − 0 = 1080. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114c3` and is now `0x7ff77a4114c7`. The instruction is 4 bytes long (`f3 0f 5c ca`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 72, line 89: `call Find_Leaf`

*which piece is there?*

```text
(gdb) x/i $rip
=> 0x7ff77a4114c7 <main.main_Box+45>:    call   0x7ff77a4120fa <Find_Leaf>
(gdb) nexti
(gdb) info registers
* rax 0x1d               29                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114cc     <main.main_Box+50>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x1b               27                   * r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47e78000, 0x0, 0x0, 0x0}, v2_double = {0x47e78000, 0x0}, v16_int8 = {0x0, 0x80, 0xe7, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47e78000, 0x0, 0x0, 0x0}, v2_int64 = {0x47e78000, 0x0}, uint128 = 0x47e78000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Find_Leaf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1d`. `rcx` was `0x5ffdb0` and is now `0x1b`. `r10` was `0x0` and is now `0x80`. `rip` was `0x7ff77a4114c7` and is now `0x7ff77a4114cc`. The instruction is 5 bytes long (`e8 2e 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 72, line 90: `imul eax, eax, 0x3D4C5B`

*mix the number into a color*

```text
(gdb) x/i $rip
=> 0x7ff77a4114cc <main.main_Box+50>:    imul   eax,eax,0x3d4c5b
(gdb) stepi
(gdb) info registers
* rax 0x6f1a64f          116500047              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114d2     <main.main_Box+56>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It multiplies with a sign: 29 × 4017243 = 116500047. The result goes into `eax`.
- **Registers:**  `rax` was `0x1d` and is now `0x6f1a64f`. `rip` was `0x7ff77a4114cc` and is now `0x7ff77a4114d2`. The instruction is 6 bytes long (`69 c0 5b 4c 3d 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 72, line 91: `and eax, 0x00FFFFFF`

*only red, green and blue*

```text
(gdb) x/i $rip
=> 0x7ff77a4114d2 <main.main_Box+56>:    and    eax,0xffffff
(gdb) stepi
(gdb) info registers
* rax 0xf1a64f           15836751               r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114d7     <main.main_Box+61>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0110 1111 0001 1010 0110 0100 1111 first0000 0000 1111 1111 1111 1111 1111 1111 second0000 0000 1111 0001 1010 0110 0100 1111 result = 15836751`
- **Registers:**  `rax` was `0x6f1a64f` and is now `0xf1a64f`. `rip` was `0x7ff77a4114d2` and is now `0x7ff77a4114d7`. The instruction is 5 bytes long (`25 ff ff ff 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 72, line 92: `or eax, 0xFF303030`

*not clear and not too dark*

```text
(gdb) x/i $rip
=> 0x7ff77a4114d7 <main.main_Box+61>:    or     eax,0xff303030
(gdb) stepi
(gdb) info registers
* rax 0xfff1b67f         4294030975             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114dc     <main.main_Box+66>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x282              [ SF IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 1111 0001 1010 0110 0100 1111 first1111 1111 0011 0000 0011 0000 0011 0000 second1111 1111 1111 0001 1011 0110 0111 1111 result = -936321`
- **Registers:**  `rax` was `0xf1a64f` and is now `0xfff1b67f`. `rip` was `0x7ff77a4114d7` and is now `0x7ff77a4114dc`. The instruction is 5 bytes long (`0d 30 30 30 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 72, line 93: `mov [rsp+32], eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff77a4114dc <main.main_Box+66>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114e0     <main.main_Box+70>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x282              [ SF IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x7f    0xb6    0xf1    0xff
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xfff1b67f` (with a sign that is -936321). Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff77a4114dc` and is now `0x7ff77a4114e0`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `7f b6 f1 ff`. The lowest byte stands first. As a number that is `0xfff1b67f` (with a sign that is -936321).

#### Step 30 of 72, line 94: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e0 <main.main_Box+70>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114e2     <main.main_Box+72>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x282              [ SF IF ]
* rcx 0x0                0                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held 27 (in hex `0x1b`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1b` and is now `0x0`. `rip` was `0x7ff77a4114e0` and is now `0x7ff77a4114e2`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 72, line 95: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e2 <main.main_Box+72>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4114e5     <main.main_Box+75>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x282              [ SF IF ]
  rcx 0x0                0                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff77a4114e2` and is now `0x7ff77a4114e5`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 72, line 96: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e5 <main.main_Box+75>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975           * r8  0x4                4                    * rip    0x7ff77a4114eb     <main.main_Box+81>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x282              [ SF IF ]
  rcx 0x0                0                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4`. `rip` was `0x7ff77a4114e5` and is now `0x7ff77a4114eb`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 72, line 97: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff77a4114eb <main.main_Box+81>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x4                4                    * rip    0x7ff77a4114f1     <main.main_Box+87>
  rbx 0x0                0                    * r9  0x4                4                      eflags 0x282              [ SF IF ]
  rcx 0x0                0                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x4`. `rip` was `0x7ff77a4114eb` and is now `0x7ff77a4114f1`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 72, line 98: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f1 <main.main_Box+87>:    call   0x7ff77a4c91d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x958bf30          156811056            * rip    0x7ff77a4114f6     <main.main_Box+92>
  rbx 0x0                0                    * r9  0x958bf30          156811056            * eflags 0x202              [ IF ]
* rcx 0x7ff77a79b048     140700888445000      * r10 0x9614000          157368320              cs     0x33               51
* rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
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
- **Registers:**  `rax` was `0xfff1b67f` and is now `0x1`. `rcx` was `0x0` and is now `0x7ff77a79b048`. `rdx` was `0x0` and is now `0x958bf30`. `r8` was `0x4` and is now `0x958bf30`. `r9` was `0x4` and is now `0x958bf30`. `r10` was `0x80` and is now `0x9614000`. `rip` was `0x7ff77a4114f1` and is now `0x7ff77a4114f6`. The instruction is 5 bytes long (`e8 da 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 72, line 99: `add ebx, 4`

*go to the right*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f6 <main.main_Box+92>:    add    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114f9     <main.main_Box+95>
* rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x202              [ IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `ebx` held `0`. The processor calculates 0 + 4 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x4`. `rip` was `0x7ff77a4114f6` and is now `0x7ff77a4114f9`. The instruction is 3 bytes long (`83 c3 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 72, line 100: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f9 <main.main_Box+95>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114ff     <main.main_Box+101>
  rbx 0x4                4                      r9  0x958bf30          156811056            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 640 (in hex `0x280`). Secretly it subtracts: 4 − 640 = -636. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff77a4114f9` and is now `0x7ff77a4114ff`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 72, line 101: `jb .main_Box`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff77a4114ff <main.main_Box+101>:    jb     0x7ff77a41149a <main.main_Box>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a41149a     <main.main_Box>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Box`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff77a4114ff` and is now `0x7ff77a41149a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 72, line 82: `cvtsi2ss xmm0, ebx`

*load X of the box*

```text
(gdb) x/i $rip
=> 0x7ff77a41149a <main.main_Box>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a41149e     <main.main_Box+4>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40800000, 0x0, 0x0, 0x0}, v2_double = {0x40800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40800000, 0x0, 0x0, 0x0}, v2_int64 = {0x40800000, 0x0}, uint128 = 0x40800000}
```

- **What:** It makes a float from the whole number 4. The result 4 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff77a41149a` and is now `0x7ff77a41149e`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 72, line 83: `mulss xmm0, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x7ff77a41149e <main.main_Box+4>:    mulss  xmm0,DWORD PTR [rip+0x119b78]        # 0x7ff77a52b01e <Units>
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114a6     <main.main_Box+12>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41333333, 0x0, 0x0, 0x0}, v2_double = {0x41333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41333333, 0x0, 0x0, 0x0}, v2_int64 = {0x41333333, 0x0}, uint128 = 0x41333333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b01e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 4 × 2.8 = 11.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a41149e` and is now `0x7ff77a4114a6`. The instruction is 8 bytes long (`f3 0f 59 05 78 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b01e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 40 of 72, line 84: `addss xmm0, [Left_Units]`

*from the left edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114a6 <main.main_Box+12>:    addss  xmm0,DWORD PTR [rip+0x119b74]        # 0x7ff77a52b022 <Left_Units>
(gdb) x/4xb 0x7ff77a52b022
0x7ff77a52b022 <Left_Units>:    0x00    0x00    0xdc    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114ae     <main.main_Box+20>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b022
0x7ff77a52b022 <Left_Units>:    0x00    0x00    0xdc    0xc2
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c5999a, 0x0, 0x0, 0x0}, v2_double = {0xc2c5999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xc5, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c5999a, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c5999a, 0x0}, uint128 = 0xc2c5999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b022`. That is the place that we call `Left_Units`. It calculates with the lowest float of each register: 11.2 + -110 = -98.8. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114a6` and is now `0x7ff77a4114ae`. The instruction is 8 bytes long (`f3 0f 58 05 74 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b022` (`Left_Units`): `00 00 dc c2`. The lowest byte stands first. Reading does not change them. As a float that is -110.

#### Step 41 of 72, line 85: `cvtsi2ss xmm2, r12d`

*load Y of the box*

```text
(gdb) x/i $rip
=> 0x7ff77a4114ae <main.main_Box+20>:    cvtsi2ss xmm2,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114b3     <main.main_Box+25>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x7ff77a4114ae` and is now `0x7ff77a4114b3`. The instruction is 5 bytes long (`f3 41 0f 2a d4`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 72, line 86: `mulss xmm2, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x7ff77a4114b3 <main.main_Box+25>:    mulss  xmm2,DWORD PTR [rip+0x119b63]        # 0x7ff77a52b01e <Units>
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114bb     <main.main_Box+33>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b01e
0x7ff77a52b01e <Units>:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b01e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114b3` and is now `0x7ff77a4114bb`. The instruction is 8 bytes long (`f3 0f 59 15 63 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b01e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 43 of 72, line 87: `movss xmm1, [Top_Units]`

*load the upper edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114bb <main.main_Box+33>:    movss  xmm1,DWORD PTR [rip+0x119b63]        # 0x7ff77a52b026 <Top_Units>
(gdb) x/4xb 0x7ff77a52b026
0x7ff77a52b026 <Top_Units>:    0x00    0x00    0x87    0x44
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114c3     <main.main_Box+41>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x7ff77a52b026
0x7ff77a52b026 <Top_Units>:    0x00    0x00    0x87    0x44
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff77a52b026`. That is the place that we call `Top_Units`. It copies one float, 4 bytes, from the memory at `[Top_Units]` into `xmm1`. The number is 1080. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff77a4114bb` and is now `0x7ff77a4114c3`. The instruction is 8 bytes long (`f3 0f 10 0d 63 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff77a52b026` (`Top_Units`): `00 00 87 44`. The lowest byte stands first. Reading does not change them. As a float that is 1080.

#### Step 44 of 72, line 88: `subss xmm1, xmm2`

*the map counts up*

```text
(gdb) x/i $rip
=> 0x7ff77a4114c3 <main.main_Box+41>:    subss  xmm1,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114c7     <main.main_Box+45>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 1080 − 0 = 1080. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff77a4114c3` and is now `0x7ff77a4114c7`. The instruction is 4 bytes long (`f3 0f 5c ca`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 72, line 89: `call Find_Leaf`

*which piece is there?*

```text
(gdb) x/i $rip
=> 0x7ff77a4114c7 <main.main_Box+45>:    call   0x7ff77a4120fa <Find_Leaf>
(gdb) nexti
(gdb) info registers
* rax 0x1d               29                     r8  0x958bf30          156811056            * rip    0x7ff77a4114cc     <main.main_Box+50>
  rbx 0x4                4                      r9  0x958bf30          156811056            * eflags 0x206              [ PF IF ]
* rcx 0x1b               27                   * r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47e4b333, 0x0, 0x0, 0x0}, v2_double = {0x47e4b333, 0x0}, v16_int8 = {0x33, 0xb3, 0xe4, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47e4b333, 0x0, 0x0, 0x0}, v2_int64 = {0x47e4b333, 0x0}, uint128 = 0x47e4b333}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Find_Leaf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1d`. `rcx` was `0x7ff77a79b048` and is now `0x1b`. `r10` was `0x9614000` and is now `0x80`. `rip` was `0x7ff77a4114c7` and is now `0x7ff77a4114cc`. The instruction is 5 bytes long (`e8 2e 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 72, line 90: `imul eax, eax, 0x3D4C5B`

*mix the number into a color*

```text
(gdb) x/i $rip
=> 0x7ff77a4114cc <main.main_Box+50>:    imul   eax,eax,0x3d4c5b
(gdb) stepi
(gdb) info registers
* rax 0x6f1a64f          116500047              r8  0x958bf30          156811056            * rip    0x7ff77a4114d2     <main.main_Box+56>
  rbx 0x4                4                      r9  0x958bf30          156811056            * eflags 0x202              [ IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It multiplies with a sign: 29 × 4017243 = 116500047. The result goes into `eax`.
- **Registers:**  `rax` was `0x1d` and is now `0x6f1a64f`. `rip` was `0x7ff77a4114cc` and is now `0x7ff77a4114d2`. The instruction is 6 bytes long (`69 c0 5b 4c 3d 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 72, line 91: `and eax, 0x00FFFFFF`

*only red, green and blue*

```text
(gdb) x/i $rip
=> 0x7ff77a4114d2 <main.main_Box+56>:    and    eax,0xffffff
(gdb) stepi
(gdb) info registers
* rax 0xf1a64f           15836751               r8  0x958bf30          156811056            * rip    0x7ff77a4114d7     <main.main_Box+61>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x202              [ IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0110 1111 0001 1010 0110 0100 1111 first0000 0000 1111 1111 1111 1111 1111 1111 second0000 0000 1111 0001 1010 0110 0100 1111 result = 15836751`
- **Registers:**  `rax` was `0x6f1a64f` and is now `0xf1a64f`. `rip` was `0x7ff77a4114d2` and is now `0x7ff77a4114d7`. The instruction is 5 bytes long (`25 ff ff ff 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 72, line 92: `or eax, 0xFF303030`

*not clear and not too dark*

```text
(gdb) x/i $rip
=> 0x7ff77a4114d7 <main.main_Box+61>:    or     eax,0xff303030
(gdb) stepi
(gdb) info registers
* rax 0xfff1b67f         4294030975             r8  0x958bf30          156811056            * rip    0x7ff77a4114dc     <main.main_Box+66>
  rbx 0x4                4                      r9  0x958bf30          156811056            * eflags 0x282              [ SF IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 1111 0001 1010 0110 0100 1111 first1111 1111 0011 0000 0011 0000 0011 0000 second1111 1111 1111 0001 1011 0110 0111 1111 result = -936321`
- **Registers:**  `rax` was `0xf1a64f` and is now `0xfff1b67f`. `rip` was `0x7ff77a4114d7` and is now `0x7ff77a4114dc`. The instruction is 5 bytes long (`0d 30 30 30 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 72, line 93: `mov [rsp+32], eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x7ff77a4114dc <main.main_Box+66>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x7f    0xb6    0xf1    0xff
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x958bf30          156811056            * rip    0x7ff77a4114e0     <main.main_Box+70>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x282              [ SF IF ]
  rcx 0x1b               27                     r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x7f    0xb6    0xf1    0xff
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xfff1b67f` (with a sign that is -936321). The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff77a4114dc` and is now `0x7ff77a4114e0`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe60`: `7f b6 f1 ff`. The same bytes stood there before, so nothing looks different.

#### Step 50 of 72, line 94: `mov ecx, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e0 <main.main_Box+70>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x958bf30          156811056            * rip    0x7ff77a4114e2     <main.main_Box+72>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x282              [ SF IF ]
* rcx 0x4                4                      r10 0x80               128                    cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `4`. Before, `ecx` held 27 (in hex `0x1b`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1b` and is now `0x4`. `rip` was `0x7ff77a4114e0` and is now `0x7ff77a4114e2`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 72, line 95: `mov edx, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e2 <main.main_Box+72>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x958bf30          156811056            * rip    0x7ff77a4114e5     <main.main_Box+75>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x282              [ SF IF ]
  rcx 0x4                4                      r10 0x80               128                    cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. Before, `edx` held `0x958bf30`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x958bf30` and is now `0x0`. `rip` was `0x7ff77a4114e2` and is now `0x7ff77a4114e5`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 72, line 96: `mov r8d, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff77a4114e5 <main.main_Box+75>:    mov    r8d,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975           * r8  0x4                4                    * rip    0x7ff77a4114eb     <main.main_Box+81>
  rbx 0x4                4                      r9  0x958bf30          156811056              eflags 0x282              [ SF IF ]
  rcx 0x4                4                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It puts the number `4` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x958bf30`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x958bf30` and is now `0x4`. `rip` was `0x7ff77a4114e5` and is now `0x7ff77a4114eb`. The instruction is 6 bytes long (`41 b8 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 72, line 97: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff77a4114eb <main.main_Box+81>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r8  0x4                4                    * rip    0x7ff77a4114f1     <main.main_Box+87>
  rbx 0x4                4                    * r9  0x4                4                      eflags 0x282              [ SF IF ]
  rcx 0x4                4                      r10 0x80               128                    cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x958bf30`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x958bf30` and is now `0x4`. `rip` was `0x7ff77a4114eb` and is now `0x7ff77a4114f1`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 72, line 98: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f1 <main.main_Box+87>:    call   0x7ff77a4c91d0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x958bf30          156811056            * rip    0x7ff77a4114f6     <main.main_Box+92>
  rbx 0x4                4                    * r9  0x958bf30          156811056            * eflags 0x202              [ IF ]
* rcx 0x7ff77a79b048     140700888445000      * r10 0x9614000          157368320              cs     0x33               51
* rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfff1b67f` and is now `0x1`. `rcx` was `0x4` and is now `0x7ff77a79b048`. `rdx` was `0x0` and is now `0x958bf30`. `r8` was `0x4` and is now `0x958bf30`. `r9` was `0x4` and is now `0x958bf30`. `r10` was `0x80` and is now `0x9614000`. `rip` was `0x7ff77a4114f1` and is now `0x7ff77a4114f6`. The instruction is 5 bytes long (`e8 da 7c 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 72, line 99: `add ebx, 4`

*go to the right*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f6 <main.main_Box+92>:    add    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114f9     <main.main_Box+95>
* rbx 0x8                8                      r9  0x958bf30          156811056              eflags 0x202              [ IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `ebx` held `4`. The processor calculates 4 + 4 = 8 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x4` and is now `0x8`. `rip` was `0x7ff77a4114f6` and is now `0x7ff77a4114f9`. The instruction is 3 bytes long (`83 c3 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 72, line 100: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x7ff77a4114f9 <main.main_Box+95>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a4114ff     <main.main_Box+101>
  rbx 0x8                8                      r9  0x958bf30          156811056            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `cmp` compares `ebx`, which holds `8`, with the number 640 (in hex `0x280`). Secretly it subtracts: 8 − 640 = -632. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff77a4114f9` and is now `0x7ff77a4114ff`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 72, line 101: `jb .main_Box`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff77a4114ff <main.main_Box+101>:    jb     0x7ff77a41149a <main.main_Box>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a41149a     <main.main_Box>
  rbx 0x8                8                      r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfff1b67f    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Box`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff77a4114ff` and is now `0x7ff77a41149a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+177
(gdb) continue
```

#### Step 58 of 72, line 102: `add r12d, 4`

*go to the next row*

```text
(gdb) x/i $rip
=> 0x7ff77a411501 <main.main_Box+103>:    add    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a411505     <main.main_Box+107>
  rbx 0x280              640                    r9  0x958bf30          156811056            * eflags 0x202              [ IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfffc74f3    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `r12d` held `0`. The processor calculates 0 + 4 = 4 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x0` and is now `0x4`. `rip` was `0x7ff77a411501` and is now `0x7ff77a411505`. The instruction is 4 bytes long (`41 83 c4 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 72, line 103: `cmp r12d, HEIGHT`

*compare with the bottom edge*

```text
(gdb) x/i $rip
=> 0x7ff77a411505 <main.main_Box+107>:    cmp    r12d,0x190
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a41150c     <main.main_Box+114>
  rbx 0x280              640                    r9  0x958bf30          156811056            * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfffc74f3    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `cmp` compares `r12d`, which holds `4`, with the number 400 (in hex `0x190`). Secretly it subtracts: 4 − 400 = -396. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff77a411505` and is now `0x7ff77a41150c`. The instruction is 7 bytes long (`41 81 fc 90 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 72, line 104: `jb .main_Row`

*repeat for all rows*

```text
(gdb) x/i $rip
=> 0x7ff77a41150c <main.main_Box+114>:    jb     0x7ff77a411498 <main.main_Row>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a411498     <main.main_Row>
  rbx 0x280              640                    r9  0x958bf30          156811056              eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfffc74f3    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Row`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff77a41150c` and is now `0x7ff77a411498`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 72, line 80: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x7ff77a411498 <main.main_Row>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x958bf30          156811056            * rip    0x7ff77a41149a     <main.main_Box>
* rbx 0x0                0                      r9  0x958bf30          156811056            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff77a79b048     140700888445000        r10 0x9614000          157368320              cs     0x33               51
  rdx 0x958bf30          156811056              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdfffc74f3    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held 640 (in hex `0x280`).
- **Registers:**  `rbx` was `0x280` and is now `0x0`. `rip` was `0x7ff77a411498` and is now `0x7ff77a41149a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+190
(gdb) continue
```

#### Step 62 of 72, line 105: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff77a41150e <main.main_Box+116>:    call   0x7ff77a413824 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff77a411513     <main.main_Box+121>
  rbx 0x280              640                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x791a80           7936640              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x39d800           3790848                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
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
- **Registers:**  `rcx` was `0x7ff77a79b048` and is now `0x791a80`. `rdx` was `0x958bf30` and is now `0x0`. `r8` was `0x958bf30` and is now `0x0`. `r9` was `0x958bf30` and is now `0x0`. `r10` was `0x9614000` and is now `0xc1f0`. `r11` was `0x5ff990` and is now `0x39d800`. `rip` was `0x7ff77a41150e` and is now `0x7ff77a411513`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 72, line 106: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff77a411513 <main.main_Box+121>:    jmp    0x7ff77a411488 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff77a411488     <main.main_Next>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x791a80           7936640                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x39d800           3790848                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff77a411513` and is now `0x7ff77a411488`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 72, line 75: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff77a411488 <main.main_Next>:    call   0x7ff77a4137e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff77a41148d     <main.main_Next+5>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x791a80           7936640              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x39d800           3790848                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff77a411488` and is now `0x7ff77a41148d`. The instruction is 5 bytes long (`e8 58 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 72, line 76: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff77a41148d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff77a41148f     <main.main_Next+7>
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x791a80           7936640                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x39d800           3790848                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff77a41148d` and is now `0x7ff77a41148f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 72, line 77: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff77a41148f <main.main_Next+7>:    je     0x7ff77a411518 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff77a411518     <main.main_Close>
  rbx 0x280              640                    r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x791a80           7936640                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x39d800           3790848                ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff77a41148f` and is now `0x7ff77a411518`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 72, line 108: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff77a411518 <main.main_Close>:    call   0x7ff77a413832 <Close_Screen>
(gdb) nexti
[Thread 24120.0x5e10 exited with code 0]
[Thread 24120.0x3780 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41151d     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
* rdx 0x7ff77a544aa3     140700885994147      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x791a80` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff77a544aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff77a544aa3`. `r11` was `0x39d800` and is now `0x246`. `rip` was `0x7ff77a411518` and is now `0x7ff77a41151d`. The instruction is 5 bytes long (`e8 15 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 72, line 110: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff77a41151d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a41151f     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
  rdx 0x7ff77a544aa3     140700885994147        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff77a7a3490    0x0000000000000001
0x5ffe60:    0x00007ffdffb277f9    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff77a41151d` and is now `0x7ff77a41151f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 72, line 111: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a41151f <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411523     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
  rdx 0x7ff77a544aa3     140700885994147        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x190              400                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff77a7a3490
0x5ffe88:    0x00007ff77a4110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff77a528140    0x00000000005ffedc
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 56 = 6291064 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe78`. `rip` was `0x7ff77a41151f` and is now `0x7ff77a411523`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 70 of 72, line 112: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a411523 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411525     <main.main_Pop_Regi…
  rbx 0x280              640                    r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
  rdx 0x7ff77a544aa3     140700885994147        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff77a7a3490    0x00007ff77a4110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff77a528140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x190` and is now `0x1`. `rip` was `0x7ff77a411523` and is now `0x7ff77a411525`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 72, line 113: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff77a411525 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a411526     <main.main_Pop_Regi…
* rbx 0x7ff77a7a3490     140700888478864        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
  rdx 0x7ff77a544aa3     140700885994147        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff77a4110c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff77a528140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff77a7a3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x280` and is now `0x7ff77a7a3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff77a411525` and is now `0x7ff77a411526`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 7a 7a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 72, line 114: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff77a411526 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff77a4110c9     <__tmainCRTStartup+…
  rbx 0x7ff77a7a3490     140700888478864        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff77a544aa3     140700885994147        cs     0x33               51
  rdx 0x7ff77a544aa3     140700885994147        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x758c50           7703632                es     0x2b               43
  rbp 0x7ff77a7a3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7587e0           7702496                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff77a528140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/42xb 0x7ff77a52b000
0x7ff77a52b000 <__data_start__>:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x7ff77a52b008 <File_Map+1>:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x7ff77a52b010 <File_Map+9>:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x7ff77a52b018 <Name_Of_Map>:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x7ff77a52b020 <Units+2>:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x7ff77a52b028 <Top_Units+2>:    0x87    0x44
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff77a4110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff77a411526` and is now `0x7ff77a4110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 41 7a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `where.asm`: the source code

```nasm
;
; FILE: where.asm
;
; DESCRIPTION:
; Solution: tells the room and the height for some places.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Room                                                ; finds the room at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Form:
  db        "%5.0f %5.0f   floor %3.0f", 10, 0                  ; one line
Places:
  dd        96.0, 192.0, 880.0, 256.0                           ; X and Y of two places
  dd        880.0, 560.0, 880.0, 800.0                          ; two more
  dd        1264.0, 256.0, 1500.0, 200.0                        ; and the last two
Places_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for the room at six places.
;
; @details No window is needed. The cuts are only numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Places]                                       ; begin with the first place
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Find_Room                                           ; which room is there?
  mov       r12, rax                                            ; keep the room
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [r12+Sector.floor]                            ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                              | **What it does**                                             |
| -------- | ------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                         | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`               | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                      | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Find_Room`                    | `Find_Room` is not in this file. The linker finds it in another file. |
| 18       | `extern Load_Map`                     | `Load_Map` is not in this file. The linker finds it in another file. |
| 19       | `extern Make_Floors`                  | `Make_Floors` is not in this file. The linker finds it in another file. |
| 20       | `extern printf`                       | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                         | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                       | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Map:`                           | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 30       | `db "../wads/book.wad", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Of_Map:`                        | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 32       | `db "MAP01", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Form:`                               | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 34       | `db "%5.0f %5.0f floor %3.0f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 35       | `Places:`                             | A name for the memory that follows. In the code, `Places` is the address of its first byte, and `[Places]` is what lies there. |
| 36       | `dd 96.0, 192.0, 880.0, 256.0`        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dd 880.0, 560.0, 880.0, 800.0`       | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 38       | `dd 1264.0, 256.0, 1500.0, 200.0`     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 39       | `Places_End:`                         | A name for the memory that follows. In the code, `Places_End` is the address of its first byte, and `[Places_End]` is what lies there. |
| 45       | `section .text`                       | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                               | The function `main` begins here. What it does: Asks for the room at six places. |
| 56       | `.main_Push_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                            | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                            | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 40`                         | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rcx, [File_Map]`                 | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                        | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `lea rcx, [Name_Of_Map]`              | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call Load_Map`                       | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 64       | `call Make_Floors`                    | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 65       | `test eax, eax`                       | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jz .main_Pop_Registers`              | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 67       | `lea rbx, [Places]`                   | It works out the address of `Places` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `.main_Next:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 69       | `movss xmm0, [rbx]`                   | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 70       | `movss xmm1, [rbx+4]`                 | It reads a float (4 bytes) from the memory at the address in `rbx` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 71       | `call Find_Room`                      | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Finds the room at a place. |
| 72       | `mov r12, rax`                        | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 73       | `lea rcx, [Form]`                     | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `cvtss2sd xmm1, [rbx]`                | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm1`. No flag changes. |
| 75       | `movq rdx, xmm1`                      | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 76       | `cvtss2sd xmm2, [rbx+4]`              | It makes a double from the float: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `xmm2`. No flag changes. |
| 77       | `movq r8, xmm2`                       | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 78       | `cvtss2sd xmm3, [r12+Sector.floor]`   | It makes a double from the float: it takes the number in memory at the address in `r12` plus the distance of the field `Sector.floor` and puts the result into `xmm3`. No flag changes. |
| 79       | `movq r9, xmm3`                       | It copies 64 bits from `xmm3` into `r9`, just as they are. Nothing is converted. No flag changes. |
| 80       | `call printf`                         | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 81       | `add rbx, 8`                          | It adds the number 8 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 82       | `lea rax, [Places_End]`               | It works out the address of `Places_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `cmp rbx, rax`                        | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 84       | `jb .main_Next`                       | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 85       | `.main_Pop_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 86       | `xor eax, eax`                        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 87       | `add rsp, 40`                         | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 88       | `pop r12`                             | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 89       | `pop rbx`                             | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 90       | `ret`                                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `where` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK083
PS> ..\engine\build.ps1 where
Built: where.exe
PS> gdb -q .\where.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff73abe1450 in main ()
(gdb) x/i $rip
=> 0x7ff73abe1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 83 where
```

#### Step 1 of 112, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73af735d0     140699822929360        r8  0x65e810           6678544              * rip    0x7ff73abe1451     <main+1>
  rbx 0x7ff73af73490     140699822929040        r9  0x659bb8           6659000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb530b9d6b5ee     199220880913902        cs     0x33               51
  rdx 0x658a60           6654560                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73acf8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff73af73490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff73abe1450` and is now `0x7ff73abe1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 f7 3a f7 7f 00 00`. As a number that is `0x7ff73af73490`.

#### Step 2 of 112, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff73af735d0     140699822929360        r8  0x65e810           6678544              * rip    0x7ff73abe1453     <main+3>
  rbx 0x7ff73af73490     140699822929040        r9  0x659bb8           6659000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb530b9d6b5ee     199220880913902        cs     0x33               51
  rdx 0x658a60           6654560                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73af73490
0x5ffe88:    0x00007ff73abe10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73acf8100    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff73abe1451` and is now `0x7ff73abe1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 112, line 59: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe1453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff73af735d0     140699822929360        r8  0x65e810           6678544              * rip    0x7ff73abe1457     <main+7>
  rbx 0x7ff73af73490     140699822929040        r9  0x659bb8           6659000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb530b9d6b5ee     199220880913902        cs     0x33               51
  rdx 0x658a60           6654560                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff73abe1453` and is now `0x7ff73abe1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 112, line 60: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff73abe1457 <main+7>:    lea    rcx,[rip+0x119ba2]        # 0x7ff73acfb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73af735d0     140699822929360        r8  0x65e810           6678544              * rip    0x7ff73abe145e     <main+14>
  rbx 0x7ff73af73490     140699822929040        r9  0x659bb8           6659000                eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb000     140699820339200        r10 0xb530b9d6b5ee     199220880913902        cs     0x33               51
  rdx 0x658a60           6654560                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb000` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff73acfb000`. `rip` was `0x7ff73abe1457` and is now `0x7ff73abe145e`. The instruction is 7 bytes long (`48 8d 0d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 112, line 61: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x7ff73abe145e <main+14>:    call   0x7ff73abe4a2c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1463     <main+19>
  rbx 0x7ff73af73490     140699822929040      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6677f8           6715384              * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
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

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73af735d0` and is now `0x1`. `rcx` was `0x7ff73acfb000` and is now `0x6677f8`. `rdx` was `0x658a60` and is now `0x10000`. `r8` was `0x65e810` and is now `0x7ffffffffffffffc`. `r9` was `0x659bb8` and is now `0x0`. `r10` was `0xb530b9d6b5ee` and is now `0x5000000000000000`. `r11` was `0x5ffe88` and is now `0x0`. `rip` was `0x7ff73abe145e` and is now `0x7ff73abe1463`. The instruction is 5 bytes long (`e8 c9 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 112, line 62: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff73abe1463 <main+19>:    lea    rcx,[rip+0x119ba7]        # 0x7ff73acfb011 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe146a     <main+26>
  rbx 0x7ff73af73490     140699822929040        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb011     140699820339217        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb011` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x6677f8` and is now `0x7ff73acfb011`. `rip` was `0x7ff73abe1463` and is now `0x7ff73abe146a`. The instruction is 7 bytes long (`48 8d 0d a7 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 112, line 63: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff73abe146a <main+26>:    call   0x7ff73abe2f4b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe146f     <main+31>
  rbx 0x7ff73af73490     140699822929040      * r9  0x650070           6619248              * eflags 0x202              [ IF ]
* rcx 0x665a34           6707764              * r10 0x1                1                      cs     0x33               51
* rdx 0x669d50           6724944              * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73acfb011` and is now `0x665a34`. `rdx` was `0x10000` and is now `0x669d50`. `r9` was `0x0` and is now `0x650070`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff73abe146a` and is now `0x7ff73abe146f`. The instruction is 5 bytes long (`e8 dc 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 112, line 64: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff73abe146f <main+31>:    call   0x7ff73abe2470 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1474     <main+36>
  rbx 0x7ff73af73490     140699822929040        r9  0x650070           6619248                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x443c0000, 0x0, 0x0, 0x0}, v2_double = {0x443c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x443c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x443c0000, 0x0}, uint128 = 0x443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x665a34` and is now `0x84`. `rdx` was `0x669d50` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff73ad70e98`. `rip` was `0x7ff73abe146f` and is now `0x7ff73abe1474`. The instruction is 5 bytes long (`e8 fc 0f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 112, line 65: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1474 <main+36>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1476     <main+38>
  rbx 0x7ff73af73490     140699822929040        r9  0x650070           6619248                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff73abe1474` and is now `0x7ff73abe1476`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 112, line 66: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff73abe1476 <main+38>:    je     0x7ff73abe14ca <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1478     <main+40>
  rbx 0x7ff73af73490     140699822929040        r9  0x650070           6619248                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff73abe1476` and is now `0x7ff73abe1478`. The instruction is 2 bytes long (`74 52`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 112, line 67: `lea rbx, [Places]`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x7ff73abe1478 <main+40>:    lea    rbx,[rip+0x119bb3]        # 0x7ff73acfb032 <Places>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
* rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb032` goes into `rbx`. This is the address of `Places`.
- **Registers:**  `rbx` was `0x7ff73af73490` and is now `0x7ff73acfb032`. `rip` was `0x7ff73abe1478` and is now `0x7ff73abe147f`. The instruction is 7 bytes long (`48 8d 1d b3 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb032
0x7ff73acfb032 <Places>:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb032
0x7ff73acfb032 <Places>:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c00000, 0x0, 0x0, 0x0}, v2_double = {0x42c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c00000, 0x0}, uint128 = 0x42c00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb032`. That is the address: `0x7ff73acfb032`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 96. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb032` (`Places`): `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 13 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb036
0x7ff73acfb036 <Places+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x202              [ IF ]
  rcx 0x84               132                    r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb036
0x7ff73acfb036 <Places+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb032`. It calculates `rbx+0x4` and gets `0x7ff73acfb036`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb036` (`Places+4`): `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 14 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248              * eflags 0x206              [ PF IF ]
* rcx 0x666c06           6712326              * r10 0x668d70           6720880                cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6715440 (in hex `0x667830`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x667830`. `rcx` was `0x84` and is now `0x666c06`. `r10` was `0x44200000443c0000` and is now `0x668d70`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x666c06           6712326                r10 0x668d70           6720880                cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                    * r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6715440 (in hex `0x667830`). Before, `r12` held `1`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x667830`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x666c06` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb032
0x7ff73acfb032 <Places>:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x5ff6b0           6289072                r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb032
0x7ff73acfb032 <Places>:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb032`. That is the address: `0x7ff73acfb032`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb032` (`Places`): `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 18 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
* rdx 0x4058000000000000 4636455816377925632    r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4058000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x5ff6b0` and is now `0x4058000000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb036
0x7ff73acfb036 <Places+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x4058000000000000 4636455816377925632    r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb036
0x7ff73acfb036 <Places+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40680000, 0x0, 0x0}, v2_double = {0x4068000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40680000, 0x0, 0x0}, v2_int64 = {0x4068000000000000, 0x0}, uint128 = 0x4068000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb032`. It calculates `rbx+0x4` and gets `0x7ff73acfb036`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 192. The result is 192. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb036` (`Places+4`): `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 20 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440              * r8  0x4068000000000000 4640959416005296128  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x4058000000000000 4636455816377925632    r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40680000, 0x0, 0x0}, v2_double = {0x4068000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40680000, 0x0, 0x0}, v2_int64 = {0x4068000000000000, 0x0}, uint128 = 0x4068000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4068000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4068000000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x667830
0x667830:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x4068000000000000 4640959416005296128  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb032     140699820339250        r9  0x650070           6619248                eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x4058000000000000 4636455816377925632    r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x667830
0x667830:    0x00    0x00    0x00    0x00
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `r12` holds 6715440 (in hex `0x667830`). That is the address: `0x667830`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x667830`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 22 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x667830           6715440                r8  0x4068000000000000 4640959416005296128  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb032     140699820339250      * r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x668d70           6720880                cs     0x33               51
  rdx 0x4058000000000000 4636455816377925632    r11 0x7ff73ad70e98     140699820822168        ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x650070` and is now `0x0`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb032     140699820339250      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5d54, 0xed76, 0x1963, 0x3e44, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d54, 0xed76, 0x1963, 0x3e44, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xed765d54, 0x3e441963, 0x0, 0x0}, v2_double = {0x3e441963ed765d54, 0x0}, v16_int8 = {0x54, 0x5d, 0x76, 0xed, 0x63, 0x19, 0x44, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d54, 0xed76, 0x1963, 0x3e44, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xed765d54, 0x3e441963, 0x0, 0x0}, v2_int64 = {0x3e441963ed765d54, 0x0}, uint128 = 0x3e441963ed765d54}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xe295f660, 0x3e317157, 0x0, 0x0}, v2_double = {0x3e317157e295f660, 0x0}, v16_int8 = {0x60, 0xf6, 0x95, 0xe2, 0x57, 0x71, 0x31, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf660, 0xe295, 0x7157, 0x3e31, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xe295f660, 0x3e317157, 0x0, 0x0}, v2_int64 = {0x3e317157e295f660, 0x0}, uint128 = 0x3e317157e295f660}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x667830` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x4058000000000000` and is now `0x10000`. `r8` was `0x4068000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x668d70` and is now `0x5ff870`. `r11` was `0x7ff73ad70e98` and is now `0x5ffca0`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb032`. The processor calculates 0x7ff73acfb032 + 8 = 0x7ff73acfb03a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb032` and is now `0x7ff73acfb03a`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb03a`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb03a − 0x7ff73acfb062 = -40. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb03a
0x7ff73acfb03a <Places+8>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb03a
0x7ff73acfb03a <Places+8>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb03a`. That is the address: `0x7ff73acfb03a`. That is the place that we call `Places+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb03a` (`Places+8`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 29 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb03e
0x7ff73acfb03e <Places+12>:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb03e
0x7ff73acfb03e <Places+12>:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb03a`. It calculates `rbx+0x4` and gets `0x7ff73acfb03e`. That is the place that we call `Places+12`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb03e` (`Places+12`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 30 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x6669ba           6711738              * r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667830           6715440                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46000000, 0x0, 0x0, 0x0}, v2_double = {0x46000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46000000, 0x0, 0x0, 0x0}, v2_int64 = {0x46000000, 0x0}, uint128 = 0x46000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6716056 (in hex `0x667a98`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x667a98`. `rcx` was `0x5ffda0` and is now `0x6669ba`. `r10` was `0x5ff870` and is now `0x6690d0`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x6669ba           6711738                r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6716056 (in hex `0x667a98`). Before, `r12` held `0x667830`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x667830` and is now `0x667a98`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x6669ba` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb03a
0x7ff73acfb03a <Places+8>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb03a
0x7ff73acfb03a <Places+8>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb03a`. That is the address: `0x7ff73acfb03a`. That is the place that we call `Places+8`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb03a` (`Places+8`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 34 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
* rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x408b800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x408b800000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb03e
0x7ff73acfb03e <Places+12>:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb03e
0x7ff73acfb03e <Places+12>:    0x00    0x00    0x80    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb03a`. It calculates `rbx+0x4` and gets `0x7ff73acfb03e`. That is the place that we call `Places+12`. It makes a double (8 bytes) from the float 256. The result is 256. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb03e` (`Places+12`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 36 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056              * r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4070000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4070000000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x667a98
0x667a98:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb03a     140699820339258        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x667a98
0x667a98:    0x00    0x00    0x00    0x00
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `r12` holds 6716056 (in hex `0x667a98`). That is the address: `0x667a98`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x667a98`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 38 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x667a98           6716056                r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb03a     140699820339258      * r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x6690d0           6721744                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4058000000000000
0x5ffe60:    0x4068000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb03a     140699820339258      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0x3e33ef3f, 0x0, 0x0}, v2_double = {0x3e33ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x33, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0x3e33ef3f, 0x0, 0x0}, v2_int64 = {0x3e33ef3fde623e25, 0x0}, uint128 = 0x3e33ef3fde623e25}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0x3e33ef3f, 0x0, 0x0}, v2_double = {0x3e33ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x33, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0x3e33, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0x3e33ef3f, 0x0, 0x0}, v2_int64 = {0x3e33ef3fde623e25, 0x0}, uint128 = 0x3e33ef3fde623e25}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x667a98` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x408b800000000000` and is now `0x10000`. `r8` was `0x4070000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x6690d0` and is now `0x5ff870`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb03a`. The processor calculates 0x7ff73acfb03a + 8 = 0x7ff73acfb042 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb03a` and is now `0x7ff73acfb042`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb042`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb042 − 0x7ff73acfb062 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb042
0x7ff73acfb042 <Places+16>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb042
0x7ff73acfb042 <Places+16>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb042`. That is the address: `0x7ff73acfb042`. That is the place that we call `Places+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb042` (`Places+16`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 45 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb046
0x7ff73acfb046 <Places+20>:    0x00    0x00    0x0c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb046
0x7ff73acfb046 <Places+20>:    0x00    0x00    0x0c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x440c0000, 0x0, 0x0, 0x0}, v2_double = {0x440c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x440c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x440c0000, 0x0}, uint128 = 0x440c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb042`. It calculates `rbx+0x4` and gets `0x7ff73acfb046`. That is the place that we call `Places+20`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 560. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb046` (`Places+20`): `00 00 0c 44`. The lowest byte stands first. Reading does not change them. As a float that is 560.

#### Step 46 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x666dc2           6712770              * r10 0x669040           6721600                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667a98           6716056                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x45800000, 0x0, 0x0, 0x0}, v2_double = {0x45800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x45, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x45800000, 0x0, 0x0, 0x0}, v2_int64 = {0x45800000, 0x0}, uint128 = 0x45800000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6715888 (in hex `0x6679f0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x6679f0`. `rcx` was `0x5ffda0` and is now `0x666dc2`. `r10` was `0x5ff870` and is now `0x669040`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x666dc2           6712770                r10 0x669040           6721600                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6715888 (in hex `0x6679f0`). Before, `r12` held `0x667a98`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x667a98` and is now `0x6679f0`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x666dc2` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb042
0x7ff73acfb042 <Places+16>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb042
0x7ff73acfb042 <Places+16>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb042`. That is the address: `0x7ff73acfb042`. That is the place that we call `Places+16`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb042` (`Places+16`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 50 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
* rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x408b800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x408b800000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb046
0x7ff73acfb046 <Places+20>:    0x00    0x00    0x0c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb046
0x7ff73acfb046 <Places+20>:    0x00    0x00    0x0c    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40818000, 0x0, 0x0}, v2_double = {0x4081800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x81, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40818000, 0x0, 0x0}, v2_int64 = {0x4081800000000000, 0x0}, uint128 = 0x4081800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb042`. It calculates `rbx+0x4` and gets `0x7ff73acfb046`. That is the place that we call `Places+20`. It makes a double (8 bytes) from the float 560. The result is 560. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb046` (`Places+20`): `00 00 0c 44`. The lowest byte stands first. Reading does not change them. As a float that is 560.

#### Step 52 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888              * r8  0x4081800000000000 4648137027911417856  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40818000, 0x0, 0x0}, v2_double = {0x4081800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x81, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40818000, 0x0, 0x0}, v2_int64 = {0x4081800000000000, 0x0}, uint128 = 0x4081800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4081800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4081800000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x6679f0
0x6679f0:    0x00    0x00    0x00    0x42
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x4081800000000000 4648137027911417856  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb042     140699820339266        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x6679f0
0x6679f0:    0x00    0x00    0x00    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40400000, 0x0, 0x0}, v2_double = {0x4040000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40400000, 0x0, 0x0}, v2_int64 = {0x4040000000000000, 0x0}, uint128 = 0x4040000000000000}
```

- **What:** First the processor works out the address. `r12` holds 6715888 (in hex `0x6679f0`). That is the address: `0x6679f0`. It makes a double (8 bytes) from the float 32. The result is 32. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x6679f0`: `00 00 00 42`. The lowest byte stands first. Reading does not change them. As a float that is 32.

#### Step 54 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x6679f0           6715888                r8  0x4081800000000000 4648137027911417856  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb042     140699820339266      * r9  0x4040000000000000 4629700416936869888    eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669040           6721600                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4070000000000000    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40400000, 0x0, 0x0}, v2_double = {0x4040000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40400000, 0x0, 0x0}, v2_int64 = {0x4040000000000000, 0x0}, uint128 = 0x4040000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4040000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4040000000000000`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb042     140699820339266      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_double = {0x3e28eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x28, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_int64 = {0x3e28eb0fd5facdae, 0x0}, uint128 = 0x3e28eb0fd5facdae}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_double = {0x3e28eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x28, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_int64 = {0x3e28eb0fd5facdae, 0x0}, uint128 = 0x3e28eb0fd5facdae}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6679f0` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x408b800000000000` and is now `0x10000`. `r8` was `0x4081800000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4040000000000000` and is now `0x2042`. `r10` was `0x669040` and is now `0x5ff870`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb042`. The processor calculates 0x7ff73acfb042 + 8 = 0x7ff73acfb04a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb042` and is now `0x7ff73acfb04a`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb04a`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb04a − 0x7ff73acfb062 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb04a
0x7ff73acfb04a <Places+24>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb04a
0x7ff73acfb04a <Places+24>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb04a`. That is the address: `0x7ff73acfb04a`. That is the place that we call `Places+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb04a` (`Places+24`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 61 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb04e
0x7ff73acfb04e <Places+28>:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb04e
0x7ff73acfb04e <Places+28>:    0x00    0x00    0x48    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44480000, 0x0, 0x0, 0x0}, v2_double = {0x44480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44480000, 0x0, 0x0, 0x0}, v2_int64 = {0x44480000, 0x0}, uint128 = 0x44480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb04a`. It calculates `rbx+0x4` and gets `0x7ff73acfb04e`. That is the place that we call `Places+28`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 800. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb04e` (`Places+28`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 62 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x666d0e           6712590              * r10 0x669100           6721792                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6679f0           6715888                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6400000, 0x0, 0x0, 0x0}, v2_double = {0xc6400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6400000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6400000, 0x0}, uint128 = 0xc6400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6716112 (in hex `0x667ad0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x667ad0`. `rcx` was `0x5ffda0` and is now `0x666d0e`. `r10` was `0x5ff870` and is now `0x669100`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 62 of the 112 steps of `where`.** You find all of them in the extra book [58-floors.pdf](../textbook/steps/58-floors.pdf).

The other steps follow in [Week 84a](../WEEK084/WEEK084a.md).

---

## More Programs

The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) shows the steps of the other programs of this chapter, too: `broken` (92), `dance` (113), `fixed` (92), `flood` (105).

[Back to Week 83](WEEK083.md)
