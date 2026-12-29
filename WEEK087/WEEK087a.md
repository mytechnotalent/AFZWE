# Week 87a: Every Line and Every Step in GDB

This is the second notebook of [Week 87](WEEK087.md), *Collision: Walls That Stop You and Stairs That Carry You*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `solid.asm`: the source code

```nasm
;
; FILE: solid.asm
;
; DESCRIPTION:
; You walk, slide, climb and fall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Solid", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map with a real body.
;
; @details Walls stop the player, and steps can be climbed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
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

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Floors`            | `Draw_Floors` is not in this file. The linker finds it in another file. |
| 19       | `extern Draw_Walls`             | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 20       | `extern Drop_Body`              | `Drop_Body` is not in this file. The linker finds it in another file. |
| 21       | `extern Fall_Body`              | `Fall_Body` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 26       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 27       | `extern Move_Body`              | `Move_Body` is not in this file. The linker finds it in another file. |
| 28       | `extern Move_X`                 | `Move_X` is not in this file. The linker finds it in a library. |
| 29       | `extern Move_Y`                 | `Move_Y` is not in this file. The linker finds it in a library. |
| 30       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 32       | `extern Place_Player`           | `Place_Player` is not in this file. The linker finds it in another file. |
| 33       | `extern Player`                 | `Player` is not in this file. The linker finds it in a library. |
| 34       | `extern Set_Eye`                | `Set_Eye` is not in this file. The linker finds it in another file. |
| 35       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 36       | `extern Start_Light`            | `Start_Light` is not in this file. The linker finds it in another file. |
| 37       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 38       | `extern Stop_Light`             | `Stop_Light` is not in this file. The linker finds it in another file. |
| 39       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 40       | `extern Turn_Player`            | `Turn_Player` is not in this file. The linker finds it in another file. |
| 41       | `extern Walk_Player`            | `Walk_Player` is not in this file. The linker finds it in another file. |
| 43       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 49       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 50       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 51       | `db "Solid", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 53       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 55       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 57       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 58       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 59       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 65       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 75       | `main:`                         | The function `main` begins here. What it does: Walks through the map with a real body. |
| 76       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 77       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 80       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 82       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 84       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 87       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 89       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 90       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 91       | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 92       | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 93       | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 94       | `call Place_Player`             | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 95       | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `call Drop_Body`                | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 97       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 98       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 99       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 100      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 101      | `call Turn_Player`              | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 102      | `call Walk_Player`              | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 103      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `movss xmm0, [Move_X]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 105      | `movss xmm1, [Move_Y]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 106      | `call Move_Body`                | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 107      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `call Fall_Body`                | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 109      | `call Set_Eye`                  | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 110      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 111      | `call Start_Light`              | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 112      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 113      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 114      | `call Stop_Light`               | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 115      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 116      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 117      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 118      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 119      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 120      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 121      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 122      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 123      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `solid` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK087
PS> ..\engine\build.ps1 solid
Built: solid.exe
PS> gdb -q .\solid.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7569d1450 in main ()
(gdb) x/i $rip
=> 0x7ff7569d1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 87 solid
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 64, line 77: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7569d1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff756d635d0     140700290528720        r8  0x66f910           6748432              * rip    0x7ff7569d1454     <main+4>
  rbx 0x7ff756d63490     140700290528400        r9  0x669e08           6725128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x12bf781eae38     20613563330104         cs     0x33               51
  rdx 0x668cb0           6720688                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff7569d1450` and is now `0x7ff7569d1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 64, line 78: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7569d1454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff756aeb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff756d635d0     140700290528720        r8  0x66f910           6748432              * rip    0x7ff7569d145b     <main+11>
  rbx 0x7ff756d63490     140700290528400        r9  0x669e08           6725128                eflags 0x206              [ PF IF ]
* rcx 0x7ff756aeb000     140700287938560        r10 0x12bf781eae38     20613563330104         cs     0x33               51
  rdx 0x668cb0           6720688                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aeb000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff756aeb000`. `rip` was `0x7ff7569d1454` and is now `0x7ff7569d145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 64, line 79: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7569d145b <main+11>:    call   0x7ff7569d37c0 <Open_Screen>
(gdb) nexti
[New Thread 25552.0x5bc4]
[New Thread 25552.0x55f4]
[New Thread 25552.0x4b7c]
[New Thread 25552.0xc28]
[Thread 25552.0xc28 exited with code 0]
[New Thread 25552.0x45fc]
[New Thread 25552.0x4b5c]
[New Thread 25552.0x665c]
[New Thread 25552.0x62d8]
[Thread 25552.0x62d8 exited with code 0]
[Thread 25552.0x45fc exited with code 1]
[New Thread 25552.0x6490]
[New Thread 25552.0x33f0]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7569d1460     <main+16>
  rbx 0x7ff756d63490     140700290528400      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x36, 0x31, 0x2d, 0x63, 0x6f, 0x6c, 0x6c, 0x69}, v8_half = {0x36, 0x31, 0x2d, 0x63, 0x6f, 0x6c, 0x6c, 0x69}, v4_float = {0x310036, 0x63002d, 0x6c006f, 0x69006c}, v2_double = {0x63002d00310036, 0x69006c006c006f}, v16_int8 = {0x36, 0x0, 0x31, 0x0, 0x2d, 0x0, 0x63, 0x0, 0x6f, 0x0, 0x6c, 0x0, 0x6c, 0x0, 0x69, 0x0}, v8_int16 = {0x36, 0x31, 0x2d, 0x63, 0x6f, 0x6c, 0x6c, 0x69}, v4_int32 = {0x310036, 0x63002d, 0x6c006f, 0x69006c}, v2_int64 = {0x63002d00310036, 0x69006c006c006f}, uint128 = 0x69006c006c006f0063002d00310036}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff756d635d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff756aeb000` and is now `0x3c`. `rdx` was `0x668cb0` and is now `0x71c18690`. `r8` was `0x66f910` and is now `0xe3830d20`. `r9` was `0x669e08` and is now `0xbeeb8da01859f727`. `r10` was `0x12bf781eae38` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7569d145b` and is now `0x7ff7569d1460`. The instruction is 5 bytes long (`e8 60 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 64, line 80: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7569d1460 <main+16>:    lea    rcx,[rip+0x119b9f]        # 0x7ff756aeb006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7569d1467     <main+23>
  rbx 0x7ff756d63490     140700290528400        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff756aeb006     140700287938566        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aeb006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff756aeb006`. `rip` was `0x7ff7569d1460` and is now `0x7ff7569d1467`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 64, line 81: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff7569d1467 <main+23>:    call   0x7ff7569d4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d146c     <main+28>
  rbx 0x7ff756d63490     140700290528400      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd10461          215024737            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff756aeb006` and is now `0xcd10461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7569d1467` and is now `0x7ff7569d146c`. The instruction is 5 bytes long (`e8 10 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 64, line 82: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7569d146c <main+28>:    lea    rcx,[rip+0x119ba9]        # 0x7ff756aeb01c <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1473     <main+35>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff756aeb01c     140700287938588        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aeb01c` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd10461` and is now `0x7ff756aeb01c`. `rip` was `0x7ff7569d146c` and is now `0x7ff7569d1473`. The instruction is 7 bytes long (`48 8d 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 64, line 83: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff7569d1473 <main+35>:    call   0x7ff7569d4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1478     <main+40>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x1116f914         286718228              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff756aeb01c` and is now `0x1116f914`. `rip` was `0x7ff7569d1473` and is now `0x7ff7569d1478`. The instruction is 5 bytes long (`e8 04 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 64, line 84: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7569d1478 <main+40>:    lea    rcx,[rip+0x119bae]        # 0x7ff756aeb02d <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d147f     <main+47>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff756aeb02d     140700287938605        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aeb02d` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x1116f914` and is now `0x7ff756aeb02d`. `rip` was `0x7ff7569d1478` and is now `0x7ff7569d147f`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 64, line 85: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff7569d147f <main+47>:    call   0x7ff7569d4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1484     <main+52>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9712f28          158412584            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff756aeb02d` and is now `0x9712f28`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff7569d147f` and is now `0x7ff7569d1484`. The instruction is 5 bytes long (`e8 f8 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 64, line 86: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff7569d1484 <main+52>:    call   0x7ff7569d3040 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1489     <main+57>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba4016c          195297644              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff756be0bdc     140700288945116        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9712f28` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba4016c`. `r11` was `0x0` and is now `0x7ff756be0bdc`. `rip` was `0x7ff7569d1484` and is now `0x7ff7569d1489`. The instruction is 5 bytes long (`e8 b7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 64, line 87: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff7569d1489 <main+57>:    lea    rcx,[rip+0x119bae]        # 0x7ff756aeb03e <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1490     <main+64>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff756aeb03e     140700287938622        r10 0xba4016c          195297644              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff756be0bdc     140700288945116        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aeb03e` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff756aeb03e`. `rip` was `0x7ff7569d1489` and is now `0x7ff7569d1490`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 64, line 88: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff7569d1490 <main+64>:    call   0x7ff7569d2f9b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1495     <main+69>
  rbx 0x7ff756d63490     140700290528400      * r9  0x660070           6684784              * eflags 0x202              [ IF ]
* rcx 0x9711164          158404964            * r10 0x1                1                      cs     0x33               51
* rdx 0xa9ba6f0          177972976            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff756aeb03e` and is now `0x9711164`. `rdx` was `0x10000` and is now `0xa9ba6f0`. `r9` was `0x0` and is now `0x660070`. `r10` was `0xba4016c` and is now `0x1`. `r11` was `0x7ff756be0bdc` and is now `0x1`. `rip` was `0x7ff7569d1490` and is now `0x7ff7569d1495`. The instruction is 5 bytes long (`e8 06 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 64, line 89: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff7569d1495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1497     <main+71>
  rbx 0x7ff756d63490     140700290528400        r9  0x660070           6684784                eflags 0x202              [ IF ]
  rcx 0x9711164          158404964              r10 0x1                1                      cs     0x33               51
  rdx 0xa9ba6f0          177972976              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7569d1495` and is now `0x7ff7569d1497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 64, line 90: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7569d1497 <main+71>:    je     0x7ff7569d1522 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d149d     <main+77>
  rbx 0x7ff756d63490     140700290528400        r9  0x660070           6684784                eflags 0x202              [ IF ]
  rcx 0x9711164          158404964              r10 0x1                1                      cs     0x33               51
  rdx 0xa9ba6f0          177972976              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7569d1497` and is now `0x7ff7569d149d`. The instruction is 6 bytes long (`0f 84 85 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 64, line 91: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff7569d149d <main+77>:    call   0x7ff7569d24c0 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14a2     <main+82>
  rbx 0x7ff756d63490     140700290528400        r9  0x660070           6684784                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff756b60e98     140700288421528        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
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
- **Registers:**  `rcx` was `0x9711164` and is now `0x84`. `rdx` was `0xa9ba6f0` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff756b60e98`. `rip` was `0x7ff7569d149d` and is now `0x7ff7569d14a2`. The instruction is 5 bytes long (`e8 1e 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 64, line 92: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff7569d14a2 <main+82>:    call   0x7ff7569d349a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff7569d14a7     <main+87>
  rbx 0x7ff756d63490     140700290528400      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff756ce1164     140700289995108        cs     0x33               51
* rdx 0x7ff7569d3292     140700286792338      * r11 0x7ff756ce0fe4     140700289994724        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff7569d3292`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x660070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff756ce1164`. `r11` was `0x7ff756b60e98` and is now `0x7ff756ce0fe4`. `rip` was `0x7ff7569d14a2` and is now `0x7ff7569d14a7`. The instruction is 5 bytes long (`e8 f3 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 64, line 93: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff7569d14a7 <main+87>:    call   0x7ff7569d2cd0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff7569d14ac     <main+92>
  rbx 0x7ff756d63490     140700290528400      * r9  0x5ffd70           6290800              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v8_half = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v4_float = {0x0, 0xff0000, 0x0, 0xff000000}, v2_double = {0xff000000000000, 0xff00000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v4_int32 = {0x0, 0xff0000, 0x0, 0xff000000}, v2_int64 = {0xff000000000000, 0xff00000000000000}, uint128 = 0xff0000000000000000ff000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v8_half = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v4_float = {0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b}, v2_double = {0x5b5b5b5b5b5b5b5b, 0x5b5b5b5b5b5b5b5b}, v16_int8 = {0x5b <repeats 16 times>}, v8_int16 = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v4_int32 = {0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b}, v2_int64 = {0x5b5b5b5b5b5b5b5b, 0x5b5b5b5b5b5b5b5b}, uint128 = 0x5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x10, 0x0, 0x0, 0x0, 0x0, 0xbaad, 0x0, 0x0}, v8_half = {0x10, 0x0, 0x0, 0x0, 0x0, 0xbaad, 0x0, 0x0}, v4_float = {0x10, 0x0, 0xbaad0000, 0x0}, v2_double = {0x10, 0xbaad0000}, v16_int8 = {0x10, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xad, 0xba, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x10, 0x0, 0x0, 0x0, 0x0, 0xbaad, 0x0, 0x0}, v4_int32 = {0x10, 0x0, 0xbaad0000, 0x0}, v2_int64 = {0x10, 0xbaad0000}, uint128 = 0xbaad00000000000000000010}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4, 0x0, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v8_half = {0x4, 0x0, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_float = {0x4, 0x0, 0x1406, 0xbaadf000}, v2_double = {0x4, 0xbaadf00000001406}, v16_int8 = {0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x6, 0x14, 0x0, 0x0, 0x0, 0xf0, 0xad, 0xba}, v8_int16 = {0x4, 0x0, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_int32 = {0x4, 0x0, 0x1406, 0xbaadf000}, v2_int64 = {0x4, 0xbaadf00000001406}, uint128 = 0xbaadf000000014060000000000000004}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v4_float = {0xbaad0000, 0x1908, 0x4, 0x0}, v2_double = {0x1908baad0000, 0x4}, v16_int8 = {0x0, 0x0, 0xad, 0xba, 0x8, 0x19, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v4_int32 = {0xbaad0000, 0x1908, 0x4, 0x0}, v2_int64 = {0x1908baad0000, 0x4}, uint128 = 0x400001908baad0000}
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x323041484345544f` and is now `0x0`. `rdx` was `0x7ff7569d3292` and is now `0xffffffff`. `r8` was `0x13` and is now `0x1`. `r9` was `0x80` and is now `0x5ffd70`. `r10` was `0x7ff756ce1164` and is now `0xfefefefefefefeff`. `r11` was `0x7ff756ce0fe4` and is now `0x8080808080808080`. `rip` was `0x7ff7569d14a7` and is now `0x7ff7569d14ac`. The instruction is 5 bytes long (`e8 24 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 64, line 94: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x7ff7569d14ac <main+92>:    call   0x7ff7569d376b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x1                1                    * rip    0x7ff7569d14b1     <main+97>
  rbx 0x7ff756d63490     140700290528400        r9  0x5ffd70           6290800              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0xa9ba560          177972576              cs     0x33               51
  rdx 0xffffffff         4294967295           * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `r10` was `0xfefefefefefefeff` and is now `0xa9ba560`. `r11` was `0x8080808080808080` and is now `0x15`. `rip` was `0x7ff7569d14ac` and is now `0x7ff7569d14b1`. The instruction is 5 bytes long (`e8 ba 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 64, line 95: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7569d14b1 <main+97>:    lea    rcx,[rip+0x11ceec]        # 0x7ff756aee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x1                1                    * rip    0x7ff7569d14b8     <main+104>
  rbx 0x7ff756d63490     140700290528400        r9  0x5ffd70           6290800                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff756aee3a4     140700287951780        r10 0xa9ba560          177972576              cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aee3a4` goes into `rcx`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff756aee3a4`. `rip` was `0x7ff7569d14b1` and is now `0x7ff7569d14b8`. The instruction is 7 bytes long (`48 8d 0d ec ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 64, line 96: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x7ff7569d14b8 <main+104>:    call   0x7ff7569d3bc8 <Drop_Body>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x1                1                    * rip    0x7ff7569d14bd     <main.main_Next>
  rbx 0x7ff756d63490     140700290528400        r9  0x5ffd70           6290800              * eflags 0x202              [ IF ]
* rcx 0x9712336          158409526            * r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_float = {0x43000000, 0x0, 0x1406, 0xbaadf000}, v2_double = {0x43000000, 0xbaadf00000001406}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x0, 0x0, 0x6, 0x14, 0x0, 0x0, 0x0, 0xf0, 0xad, 0xba}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_int32 = {0x43000000, 0x0, 0x1406, 0xbaadf000}, v2_int64 = {0x43000000, 0xbaadf00000001406}, uint128 = 0xbaadf000000014060000000043000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x7ff756aee3a4` and is now `0x9712336`. `r10` was `0xa9ba560` and is now `0xa9b5e60`. `rip` was `0x7ff7569d14b8` and is now `0x7ff7569d14bd`. The instruction is 5 bytes long (`e8 0b 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 64, line 98: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7569d14bd <main.main_Next>:    call   0x7ff7569d37e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c2     <main.main_Next+5>
  rbx 0x7ff756d63490     140700290528400      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9712336` and is now `0x5ffdc0`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x5ffd70` and is now `0x10000`. `r10` was `0xa9b5e60` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff7569d14bd` and is now `0x7ff7569d14c2`. The instruction is 5 bytes long (`e8 23 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 64, line 99: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c4     <main.main_Next+7>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7569d14c2` and is now `0x7ff7569d14c4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 64, line 100: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c4 <main.main_Next+7>:    je     0x7ff7569d1522 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c6     <main.main_Next+9>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7569d14c4` and is now `0x7ff7569d14c6`. The instruction is 2 bytes long (`74 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 64, line 101: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c6 <main.main_Next+9>:    call   0x7ff7569d354b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14cb     <main.main_Next+14>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff756aeb084     140700287938692        cs     0x33               51
* rdx 0x109              265                  * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff756aeb084`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff7569d14c6` and is now `0x7ff7569d14cb`. The instruction is 5 bytes long (`e8 80 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 64, line 102: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14cb <main.main_Next+14>:    call   0x7ff7569d3615 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14d0     <main.main_Next+19>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff756aeb084     140700287938692        cs     0x33               51
* rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7569d14cb` and is now `0x7ff7569d14d0`. The instruction is 5 bytes long (`e8 45 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 64, line 103: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7569d14d0 <main.main_Next+19>:    lea    rcx,[rip+0x11cecd]        # 0x7ff756aee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14d7     <main.main_Next+26>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aee3a4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff756aee3a4`. `rip` was `0x7ff7569d14d0` and is now `0x7ff7569d14d7`. The instruction is 7 bytes long (`48 8d 0d cd ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 64, line 104: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff7569d14d7 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x317b0d]        # 0x7ff756ce8fec <Move_X>
(gdb) x/4xb 0x7ff756ce8fec
0x7ff756ce8fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14df     <main.main_Next+34>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) x/4xb 0x7ff756ce8fec
0x7ff756ce8fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff756ce8fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7569d14d7` and is now `0x7ff7569d14df`. The instruction is 8 bytes long (`f3 0f 10 05 0d 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff756ce8fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 28 of 64, line 105: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff7569d14df <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x317b09]        # 0x7ff756ce8ff0 <Move_Y>
(gdb) x/4xb 0x7ff756ce8ff0
0x7ff756ce8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14e7     <main.main_Next+42>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) x/4xb 0x7ff756ce8ff0
0x7ff756ce8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff756ce8ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7569d14df` and is now `0x7ff7569d14e7`. The instruction is 8 bytes long (`f3 0f 10 0d 09 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff756ce8ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 29 of 64, line 106: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff7569d14e7 <main.main_Next+42>:    call   0x7ff7569d3aea <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14ec     <main.main_Next+47>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780      * r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff756aeb084` and is now `0xa9b5e60`. `rip` was `0x7ff7569d14e7` and is now `0x7ff7569d14ec`. The instruction is 5 bytes long (`e8 fe 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 64, line 107: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7569d14ec <main.main_Next+47>:    lea    rcx,[rip+0x11ceb1]        # 0x7ff756aee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14f3     <main.main_Next+54>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aee3a4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff7569d14ec` and is now `0x7ff7569d14f3`. The instruction is 7 bytes long (`48 8d 0d b1 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 64, line 108: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff7569d14f3 <main.main_Next+54>:    call   0x7ff7569d3b57 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14f8     <main.main_Next+59>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7569d14f3` and is now `0x7ff7569d14f8`. The instruction is 5 bytes long (`e8 5f 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 64, line 109: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff7569d14f8 <main.main_Next+59>:    call   0x7ff7569d370f <Set_Eye>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14fd     <main.main_Next+64>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7569d14f8` and is now `0x7ff7569d14fd`. The instruction is 5 bytes long (`e8 12 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 64, line 110: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff7569d14fd <main.main_Next+64>:    call   0x7ff7569d4932 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x950d1c0          156291520            * rip    0x7ff7569d1502     <main.main_Next+69>
  rbx 0x7ff756d63490     140700290528400      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x950d280          156291712              r10 0xa9b5e60          177954400              cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xdf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, uint128 = 0xc2df79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xdf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, uint128 = 0xc2df79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xcf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, uint128 = 0xc2cf79d3000000003d26c2ee3f7fca11}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff756aee3a4` and is now `0x950d280`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x950d1c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff7569d14fd` and is now `0x7ff7569d1502`. The instruction is 5 bytes long (`e8 30 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 64, line 111: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff7569d1502 <main.main_Next+69>:    call   0x7ff7569d2cf4 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9b10b0          177934512            * rip    0x7ff7569d1507     <main.main_Next+74>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0xa9b5e60          177954400              cs     0x33               51
* rdx 0xaa0c860          178309216              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x950d280` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa0c860`. `r8` was `0x950d1c0` and is now `0xa9b10b0`. `rip` was `0x7ff7569d1502` and is now `0x7ff7569d1507`. The instruction is 5 bytes long (`e8 ed 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 64, line 112: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff7569d1507 <main.main_Next+74>:    call   0x7ff7569d4ff7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff756d5b048     140700290494536      * r8  0x956f9f0          156695024            * rip    0x7ff7569d150c     <main.main_Next+79>
  rbx 0x7ff756d63490     140700290528400      * r9  0x956f9f0          156695024            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9620fd0          157421520              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x7ff756d5b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa0c860` and is now `0x0`. `r8` was `0xa9b10b0` and is now `0x956f9f0`. `r9` was `0x0` and is now `0x956f9f0`. `r10` was `0xa9b5e60` and is now `0x9620fd0`. `rip` was `0x7ff7569d1507` and is now `0x7ff7569d150c`. The instruction is 5 bytes long (`e8 eb 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 64, line 113: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff7569d150c <main.main_Next+79>:    call   0x7ff7569d263d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff756d5b048     140700290494536        r8  0x956f9f0          156695024            * rip    0x7ff7569d1511     <main.main_Next+84>
  rbx 0x7ff756d63490     140700290528400        r9  0x956f9f0          156695024              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9620fd0          157421520              cs     0x33               51
* rdx 0x7ff756d5b048     140700290494536      * r11 0x7ff756d563f0     140700290474992        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff756d5b048`. `r11` was `0x0` and is now `0x7ff756d563f0`. `rip` was `0x7ff7569d150c` and is now `0x7ff7569d1511`. The instruction is 5 bytes long (`e8 2c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 64, line 114: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff7569d1511 <main.main_Next+84>:    call   0x7ff7569d2d09 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9b10b0          177934512            * rip    0x7ff7569d1516     <main.main_Next+89>
  rbx 0x7ff756d63490     140700290528400      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x9558d30          156601648            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x0}, v2_double = {0xd08, 0x0}, v16_int8 = {0x8, 0xd, 0x0 <repeats 14 times>}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x0}, v2_int64 = {0xd08, 0x0}, uint128 = 0xd08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xca11, 0x3f7f, 0xca11, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xca11, 0x3f7f, 0xca11, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7fca11, 0x3f7fca11, 0x0, 0x0}, v2_double = {0x3f7fca113f7fca11, 0x0}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0x11, 0xca, 0x7f, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xca11, 0x3f7f, 0xca11, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7fca11, 0x3f7fca11, 0x0, 0x0}, v2_int64 = {0x3f7fca113f7fca11, 0x0}, uint128 = 0x3f7fca113f7fca11}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff756d5b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff756d5b048` and is now `0x9558d30`. `r8` was `0x956f9f0` and is now `0xa9b10b0`. `r9` was `0x956f9f0` and is now `0x1405`. `r10` was `0x9620fd0` and is now `0x4`. `r11` was `0x7ff756d563f0` and is now `0x5ff9a0`. `rip` was `0x7ff7569d1511` and is now `0x7ff7569d1516`. The instruction is 5 bytes long (`e8 f3 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 64, line 115: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff7569d1516 <main.main_Next+89>:    call   0x7ff7569d497e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x954efc0          156561344            * rip    0x7ff7569d151b     <main.main_Next+94>
  rbx 0x7ff756d63490     140700290528400      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x95515a0          156571040              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x95515a0`. `rdx` was `0x9558d30` and is now `0x5ffe28`. `r8` was `0xa9b10b0` and is now `0x954efc0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff7569d1516` and is now `0x7ff7569d151b`. The instruction is 5 bytes long (`e8 63 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 64, line 116: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7569d151b <main.main_Next+94>:    call   0x7ff7569d3824 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7569d1520     <main.main_Next+99>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x69c4a0           6931616              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x95515a0` and is now `0x69c4a0`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x954efc0` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x0` and is now `0x2e4800`. `rip` was `0x7ff7569d151b` and is now `0x7ff7569d1520`. The instruction is 5 bytes long (`e8 04 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 64, line 117: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7569d1520 <main.main_Next+99>:    jmp    0x7ff7569d14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7569d14bd     <main.main_Next>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x69c4a0           6931616                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7569d1520` and is now `0x7ff7569d14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 64, line 98: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7569d14bd <main.main_Next>:    call   0x7ff7569d37e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c2     <main.main_Next+5>
  rbx 0x7ff756d63490     140700290528400      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x69c4a0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x2e4800` and is now `0x246`. `rip` was `0x7ff7569d14bd` and is now `0x7ff7569d14c2`. The instruction is 5 bytes long (`e8 23 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 64, line 99: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c4     <main.main_Next+7>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7569d14c2` and is now `0x7ff7569d14c4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 64, line 100: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c4 <main.main_Next+7>:    je     0x7ff7569d1522 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14c6     <main.main_Next+9>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7569d14c4` and is now `0x7ff7569d14c6`. The instruction is 2 bytes long (`74 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 64, line 101: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14c6 <main.main_Next+9>:    call   0x7ff7569d354b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14cb     <main.main_Next+14>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff756aeb084     140700287938692        cs     0x33               51
* rdx 0x109              265                  * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff756aeb084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff7569d14c6` and is now `0x7ff7569d14cb`. The instruction is 5 bytes long (`e8 80 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 64, line 102: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7569d14cb <main.main_Next+14>:    call   0x7ff7569d3615 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14d0     <main.main_Next+19>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff756aeb084     140700287938692        cs     0x33               51
* rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7569d14cb` and is now `0x7ff7569d14d0`. The instruction is 5 bytes long (`e8 45 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 64, line 103: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7569d14d0 <main.main_Next+19>:    lea    rcx,[rip+0x11cecd]        # 0x7ff756aee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14d7     <main.main_Next+26>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aee3a4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff756aee3a4`. `rip` was `0x7ff7569d14d0` and is now `0x7ff7569d14d7`. The instruction is 7 bytes long (`48 8d 0d cd ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 64, line 104: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff7569d14d7 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x317b0d]        # 0x7ff756ce8fec <Move_X>
(gdb) x/4xb 0x7ff756ce8fec
0x7ff756ce8fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14df     <main.main_Next+34>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) x/4xb 0x7ff756ce8fec
0x7ff756ce8fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff756ce8fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7569d14d7` and is now `0x7ff7569d14df`. The instruction is 8 bytes long (`f3 0f 10 05 0d 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff756ce8fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 48 of 64, line 105: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff7569d14df <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x317b09]        # 0x7ff756ce8ff0 <Move_Y>
(gdb) x/4xb 0x7ff756ce8ff0
0x7ff756ce8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14e7     <main.main_Next+42>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0x7ff756aeb084     140700287938692        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) x/4xb 0x7ff756ce8ff0
0x7ff756ce8ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff756ce8ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7569d14df` and is now `0x7ff7569d14e7`. The instruction is 8 bytes long (`f3 0f 10 0d 09 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff756ce8ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 49 of 64, line 106: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff7569d14e7 <main.main_Next+42>:    call   0x7ff7569d3aea <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14ec     <main.main_Next+47>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780      * r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff756aeb084` and is now `0xa9b5e60`. `rip` was `0x7ff7569d14e7` and is now `0x7ff7569d14ec`. The instruction is 5 bytes long (`e8 fe 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 64, line 107: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7569d14ec <main.main_Next+47>:    lea    rcx,[rip+0x11ceb1]        # 0x7ff756aee3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14f3     <main.main_Next+54>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff756aee3a4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff7569d14ec` and is now `0x7ff7569d14f3`. The instruction is 7 bytes long (`48 8d 0d b1 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 64, line 108: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff7569d14f3 <main.main_Next+54>:    call   0x7ff7569d3b57 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14f8     <main.main_Next+59>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7569d14f3` and is now `0x7ff7569d14f8`. The instruction is 5 bytes long (`e8 5f 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 64, line 109: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff7569d14f8 <main.main_Next+59>:    call   0x7ff7569d370f <Set_Eye>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d14fd     <main.main_Next+64>
  rbx 0x7ff756d63490     140700290528400        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff756aee3a4     140700287951780        r10 0xa9b5e60          177954400              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7569d14f8` and is now `0x7ff7569d14fd`. The instruction is 5 bytes long (`e8 12 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 64, line 110: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff7569d14fd <main.main_Next+64>:    call   0x7ff7569d4932 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x954efc0          156561344            * rip    0x7ff7569d1502     <main.main_Next+69>
  rbx 0x7ff756d63490     140700290528400      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x954f080          156561536              r10 0xa9b5e60          177954400              cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xee, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, uint128 = 0xc2ee9b3e000000003da69f883f7f271a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xee, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, uint128 = 0xc2ee9b3e000000003da69f883f7f271a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xde, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, uint128 = 0xc2de9b3e000000003da69f883f7f271a}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff756aee3a4` and is now `0x954f080`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x954efc0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff7569d14fd` and is now `0x7ff7569d1502`. The instruction is 5 bytes long (`e8 30 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 64, line 111: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff7569d1502 <main.main_Next+69>:    call   0x7ff7569d2cf4 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9b10b0          177934512            * rip    0x7ff7569d1507     <main.main_Next+74>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0xa9b5e60          177954400              cs     0x33               51
* rdx 0xaa0c860          178309216              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x954f080` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa0c860`. `r8` was `0x954efc0` and is now `0xa9b10b0`. `rip` was `0x7ff7569d1502` and is now `0x7ff7569d1507`. The instruction is 5 bytes long (`e8 ed 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 64, line 112: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff7569d1507 <main.main_Next+74>:    call   0x7ff7569d4ff7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff756d5b048     140700290494536      * r8  0x956f9f0          156695024            * rip    0x7ff7569d150c     <main.main_Next+79>
  rbx 0x7ff756d63490     140700290528400      * r9  0x956f9f0          156695024            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9620fd0          157421520              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x7ff756d5b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa0c860` and is now `0x0`. `r8` was `0xa9b10b0` and is now `0x956f9f0`. `r9` was `0x0` and is now `0x956f9f0`. `r10` was `0xa9b5e60` and is now `0x9620fd0`. `rip` was `0x7ff7569d1507` and is now `0x7ff7569d150c`. The instruction is 5 bytes long (`e8 eb 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 64, line 113: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff7569d150c <main.main_Next+79>:    call   0x7ff7569d263d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff756d5b048     140700290494536        r8  0x956f9f0          156695024            * rip    0x7ff7569d1511     <main.main_Next+84>
  rbx 0x7ff756d63490     140700290528400        r9  0x956f9f0          156695024              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9620fd0          157421520              cs     0x33               51
* rdx 0x7ff756d5b048     140700290494536      * r11 0x7ff756d563f0     140700290474992        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff756d5b048`. `r11` was `0x0` and is now `0x7ff756d563f0`. `rip` was `0x7ff7569d150c` and is now `0x7ff7569d1511`. The instruction is 5 bytes long (`e8 2c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 64, line 114: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff7569d1511 <main.main_Next+84>:    call   0x7ff7569d2d09 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9b10b0          177934512            * rip    0x7ff7569d1516     <main.main_Next+89>
  rbx 0x7ff756d63490     140700290528400      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x9558d30          156601648            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x7ffd}, v2_double = {0xd08, 0x7ffd00000000}, v16_int8 = {0x8, 0xd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xd08, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000d08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x271a, 0x3f7f, 0x271a, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x271a, 0x3f7f, 0x271a, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f271a, 0x3f7f271a, 0x0, 0x0}, v2_double = {0x3f7f271a3f7f271a, 0x0}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x1a, 0x27, 0x7f, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x271a, 0x3f7f, 0x271a, 0x3f7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f271a, 0x3f7f271a, 0x0, 0x0}, v2_int64 = {0x3f7f271a3f7f271a, 0x0}, uint128 = 0x3f7f271a3f7f271a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff756d5b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff756d5b048` and is now `0x9558d30`. `r8` was `0x956f9f0` and is now `0xa9b10b0`. `r9` was `0x956f9f0` and is now `0x1405`. `r10` was `0x9620fd0` and is now `0x4`. `r11` was `0x7ff756d563f0` and is now `0x5ff9a0`. `rip` was `0x7ff7569d1511` and is now `0x7ff7569d1516`. The instruction is 5 bytes long (`e8 f3 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 64, line 115: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff7569d1516 <main.main_Next+89>:    call   0x7ff7569d497e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x950d1c0          156291520            * rip    0x7ff7569d151b     <main.main_Next+94>
  rbx 0x7ff756d63490     140700290528400      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x950f7a0          156301216              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x950f7a0`. `rdx` was `0x9558d30` and is now `0x5ffe28`. `r8` was `0xa9b10b0` and is now `0x950d1c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff7569d1516` and is now `0x7ff7569d151b`. The instruction is 5 bytes long (`e8 63 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 64, line 116: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7569d151b <main.main_Next+94>:    call   0x7ff7569d3824 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7569d1520     <main.main_Next+99>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x69c4a0           6931616              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x202b, 0xf2a3, 0x9865, 0x3ff4, 0x202b, 0xf2a3, 0x9865, 0x3ff4}, v8_half = {0x202b, 0xf2a3, 0x9865, 0x3ff4, 0x202b, 0xf2a3, 0x9865, 0x3ff4}, v4_float = {0xf2a3202b, 0x3ff49865, 0xf2a3202b, 0x3ff49865}, v2_double = {0x3ff49865f2a3202b, 0x3ff49865f2a3202b}, v16_int8 = {0x2b, 0x20, 0xa3, 0xf2, 0x65, 0x98, 0xf4, 0x3f, 0x2b, 0x20, 0xa3, 0xf2, 0x65, 0x98, 0xf4, 0x3f}, v8_int16 = {0x202b, 0xf2a3, 0x9865, 0x3ff4, 0x202b, 0xf2a3, 0x9865, 0x3ff4}, v4_int32 = {0xf2a3202b, 0x3ff49865, 0xf2a3202b, 0x3ff49865}, v2_int64 = {0x3ff49865f2a3202b, 0x3ff49865f2a3202b}, uint128 = 0x3ff49865f2a3202b3ff49865f2a3202b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5ad0, 0xf84e, 0xf15b, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5ad0, 0xf84e, 0xf15b, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf84e5ad0, 0x3fb7f15b, 0x0, 0x0}, v2_double = {0x3fb7f15bf84e5ad0, 0x0}, v16_int8 = {0xd0, 0x5a, 0x4e, 0xf8, 0x5b, 0xf1, 0xb7, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5ad0, 0xf84e, 0xf15b, 0x3fb7, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf84e5ad0, 0x3fb7f15b, 0x0, 0x0}, v2_int64 = {0x3fb7f15bf84e5ad0, 0x0}, uint128 = 0x3fb7f15bf84e5ad0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x950f7a0` and is now `0x69c4a0`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x950d1c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x2e4800`. `rip` was `0x7ff7569d151b` and is now `0x7ff7569d1520`. The instruction is 5 bytes long (`e8 04 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 64, line 117: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7569d1520 <main.main_Next+99>:    jmp    0x7ff7569d14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7569d14bd     <main.main_Next>
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x69c4a0           6931616                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7569d1520` and is now `0x7ff7569d14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+116
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+210
(gdb) continue
```

#### Step 61 of 64, line 119: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7569d1522 <main.main_Close>:    call   0x7ff7569d3832 <Close_Screen>
(gdb) nexti
[Thread 25552.0x33f0 exited with code 0]
[Thread 25552.0x6490 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1527     <main.main_Pop_Regi…
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff756b04aa3     140700288043683        cs     0x33               51
* rdx 0x7ff756b04aa3     140700288043683      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x69c4a0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff756b04aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x6f` and is now `0x7ff756b04aa3`. `r11` was `0x2e4800` and is now `0x246`. `rip` was `0x7ff7569d1522` and is now `0x7ff7569d1527`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 64, line 121: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7569d1527 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d1529     <main.main_Pop_Regi…
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff756b04aa3     140700288043683        cs     0x33               51
  rdx 0x7ff756b04aa3     140700288043683        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff756d63490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff756d63490
0x5ffe80:    0x0000000000000001    0x00007ff7569d10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7569d1527` and is now `0x7ff7569d1529`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 64, line 122: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7569d1529 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d152d     <main.main_Pop_Regi…
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff756b04aa3     140700288043683        cs     0x33               51
  rdx 0x7ff756b04aa3     140700288043683        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7569d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff756ae8140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff7569d1529` and is now `0x7ff7569d152d`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 64, line 123: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7569d152d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7569d10c9     <__tmainCRTStartup+…
  rbx 0x7ff756d63490     140700290528400        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff756b04aa3     140700288043683        cs     0x33               51
  rdx 0x7ff756b04aa3     140700288043683        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x668cb0           6720688                es     0x2b               43
  rbp 0x7ff756d63498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x668840           6719552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff756ae8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7569d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7569d152d` and is now `0x7ff7569d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9d 56 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## More Programs

The extra book [61-collision.pdf](../textbook/steps/61-collision.pdf) shows the steps of the other programs of this chapter, too: `broken` (66), `fixed` (70), `ice` (82), `jump` (740), `stand` (122), `sticky` (80).

[Back to Week 87](WEEK087.md)
