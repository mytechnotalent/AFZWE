# Week 86a: Every Line and Every Step in GDB

This is the second notebook of [Week 86](WEEK086.md), *Looking and Walking: Your Feet, Your Head, Your Mouse*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `walk.asm`: the source code

```nasm
;
; FILE: walk.asm
;
; DESCRIPTION:
; You walk through the map, and through its walls.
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
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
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
  db        "Walk", 0                                           ; title of the window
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
; @brief   Walks through the map.
;
; @details Walls don't stop the player yet.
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
  movss     xmm0, [Player+Body.x]                               ; load X
  addss     xmm0, [Move_X]                                      ; go this way
  movss     [Player+Body.x], xmm0                               ; store it
  movss     xmm0, [Player+Body.y]                               ; load Y
  addss     xmm0, [Move_Y]                                      ; go this way
  movss     [Player+Body.y], xmm0                               ; store it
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
| 21       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 25       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 26       | `extern Move_X`                 | `Move_X` is not in this file. The linker finds it in a library. |
| 27       | `extern Move_Y`                 | `Move_Y` is not in this file. The linker finds it in a library. |
| 28       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 29       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 30       | `extern Place_Player`           | `Place_Player` is not in this file. The linker finds it in another file. |
| 31       | `extern Player`                 | `Player` is not in this file. The linker finds it in a library. |
| 32       | `extern Set_Eye`                | `Set_Eye` is not in this file. The linker finds it in another file. |
| 33       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 34       | `extern Start_Light`            | `Start_Light` is not in this file. The linker finds it in another file. |
| 35       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 36       | `extern Stop_Light`             | `Stop_Light` is not in this file. The linker finds it in another file. |
| 37       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 38       | `extern Turn_Player`            | `Turn_Player` is not in this file. The linker finds it in another file. |
| 39       | `extern Walk_Player`            | `Walk_Player` is not in this file. The linker finds it in another file. |
| 41       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 47       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 48       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 49       | `db "Walk", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 50       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 51       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 53       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 55       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 57       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 63       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 73       | `main:`                         | The function `main` begins here. What it does: Walks through the map. |
| 74       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 75       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 78       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 80       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 82       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 84       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 85       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 87       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 88       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 89       | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 90       | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 91       | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 92       | `call Place_Player`             | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 93       | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 94       | `call Drop_Body`                | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 95       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 96       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 97       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 98       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 99       | `call Turn_Player`              | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 100      | `call Walk_Player`              | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 101      | `movss xmm0, [Player+Body.x]`   | It reads a float (4 bytes) from the memory at the address of `Player` plus the distance of the field `Body.x` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 102      | `addss xmm0, [Move_X]`          | It adds the number in memory at the place that is called `Move_X` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 103      | `movss [Player+Body.x], xmm0`   | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Player` plus the distance of the field `Body.x`. No flag changes. |
| 104      | `movss xmm0, [Player+Body.y]`   | It reads a float (4 bytes) from the memory at the address of `Player` plus the distance of the field `Body.y` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 105      | `addss xmm0, [Move_Y]`          | It adds the number in memory at the place that is called `Move_Y` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 106      | `movss [Player+Body.y], xmm0`   | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Player` plus the distance of the field `Body.y`. No flag changes. |
| 107      | `call Set_Eye`                  | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 108      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 109      | `call Start_Light`              | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 110      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 111      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 112      | `call Stop_Light`               | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 113      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 114      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 115      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 116      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 117      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 118      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 119      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 120      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 121      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `walk` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK086
PS> ..\engine\build.ps1 walk
Built: walk.exe
PS> gdb -q .\walk.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6239f1450 in main ()
(gdb) x/i $rip
=> 0x7ff6239f1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 86 walk
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 64, line 75: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6239f1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff623d835d0     140695140054480        r8  0x66f8f0           6748400              * rip    0x7ff6239f1454     <main+4>
  rbx 0x7ff623d83490     140695140054160        r9  0x669dd8           6725080                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xec7d557b46f9     260023049209593        cs     0x33               51
  rdx 0x668c80           6720640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6239f1450` and is now `0x7ff6239f1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 64, line 76: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6239f1454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff623b0b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff623d835d0     140695140054480        r8  0x66f8f0           6748400              * rip    0x7ff6239f145b     <main+11>
  rbx 0x7ff623d83490     140695140054160        r9  0x669dd8           6725080                eflags 0x206              [ PF IF ]
* rcx 0x7ff623b0b000     140695137464320        r10 0xec7d557b46f9     260023049209593        cs     0x33               51
  rdx 0x668c80           6720640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff623b0b000`. `rip` was `0x7ff6239f1454` and is now `0x7ff6239f145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 64, line 77: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6239f145b <main+11>:    call   0x7ff6239f37d0 <Open_Screen>
(gdb) nexti
[New Thread 24940.0x5240]
[New Thread 24940.0x55e8]
[New Thread 24940.0x6898]
[New Thread 24940.0x6ad4]
[Thread 24940.0x6ad4 exited with code 0]
[New Thread 24940.0x5f64]
[New Thread 24940.0x431c]
[New Thread 24940.0x61e8]
[New Thread 24940.0x1c0]
[Thread 24940.0x1c0 exited with code 0]
[Thread 24940.0x5f64 exited with code 1]
[New Thread 24940.0xef4]
[New Thread 24940.0x3094]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6239f1460     <main+16>
  rbx 0x7ff623d83490     140695140054160      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x36, 0x30, 0x2d, 0x77, 0x61, 0x6c, 0x6b, 0x5c}, v8_half = {0x36, 0x30, 0x2d, 0x77, 0x61, 0x6c, 0x6b, 0x5c}, v4_float = {0x300036, 0x77002d, 0x6c0061, 0x5c006b}, v2_double = {0x77002d00300036, 0x5c006b006c0061}, v16_int8 = {0x36, 0x0, 0x30, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x61, 0x0, 0x6c, 0x0, 0x6b, 0x0, 0x5c, 0x0}, v8_int16 = {0x36, 0x30, 0x2d, 0x77, 0x61, 0x6c, 0x6b, 0x5c}, v4_int32 = {0x300036, 0x77002d, 0x6c0061, 0x5c006b}, v2_int64 = {0x77002d00300036, 0x5c006b006c0061}, uint128 = 0x5c006b006c00610077002d00300036}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff623d835d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff623b0b000` and is now `0x3c`. `rdx` was `0x668c80` and is now `0x71c18690`. `r8` was `0x66f8f0` and is now `0xe3830d20`. `r9` was `0x669dd8` and is now `0xbeeb8da01859f727`. `r10` was `0xec7d557b46f9` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6239f145b` and is now `0x7ff6239f1460`. The instruction is 5 bytes long (`e8 70 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 64, line 78: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6239f1460 <main+16>:    lea    rcx,[rip+0x119b9e]        # 0x7ff623b0b005 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6239f1467     <main+23>
  rbx 0x7ff623d83490     140695140054160        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff623b0b005     140695137464325        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0b005` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff623b0b005`. `rip` was `0x7ff6239f1460` and is now `0x7ff6239f1467`. The instruction is 7 bytes long (`48 8d 0d 9e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 64, line 79: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6239f1467 <main+23>:    call   0x7ff6239f4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f146c     <main+28>
  rbx 0x7ff623d83490     140695140054160      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd1d461          215077985            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff623b0b005` and is now `0xcd1d461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6239f1467` and is now `0x7ff6239f146c`. The instruction is 5 bytes long (`e8 20 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 64, line 80: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6239f146c <main+28>:    lea    rcx,[rip+0x119ba8]        # 0x7ff623b0b01b <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1473     <main+35>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff623b0b01b     140695137464347        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0b01b` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd1d461` and is now `0x7ff623b0b01b`. `rip` was `0x7ff6239f146c` and is now `0x7ff6239f1473`. The instruction is 7 bytes long (`48 8d 0d a8 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 64, line 81: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6239f1473 <main+35>:    call   0x7ff6239f4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1478     <main+40>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11169914         286693652              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff623b0b01b` and is now `0x11169914`. `rip` was `0x7ff6239f1473` and is now `0x7ff6239f1478`. The instruction is 5 bytes long (`e8 14 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 64, line 82: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6239f1478 <main+40>:    lea    rcx,[rip+0x119bad]        # 0x7ff623b0b02c <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f147f     <main+47>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff623b0b02c     140695137464364        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0b02c` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x11169914` and is now `0x7ff623b0b02c`. `rip` was `0x7ff6239f1478` and is now `0x7ff6239f147f`. The instruction is 7 bytes long (`48 8d 0d ad 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 64, line 83: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6239f147f <main+47>:    call   0x7ff6239f4a8c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1484     <main+52>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9b26e38          162688568            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff623b0b02c` and is now `0x9b26e38`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff6239f147f` and is now `0x7ff6239f1484`. The instruction is 5 bytes long (`e8 08 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 64, line 84: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6239f1484 <main+52>:    call   0x7ff6239f3050 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1489     <main+57>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba4d16c          195350892              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff623c00bdc     140695138470876        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9b26e38` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba4d16c`. `r11` was `0x0` and is now `0x7ff623c00bdc`. `rip` was `0x7ff6239f1484` and is now `0x7ff6239f1489`. The instruction is 5 bytes long (`e8 c7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 64, line 85: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6239f1489 <main+57>:    lea    rcx,[rip+0x119bad]        # 0x7ff623b0b03d <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1490     <main+64>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff623b0b03d     140695137464381        r10 0xba4d16c          195350892              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff623c00bdc     140695138470876        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0b03d` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff623b0b03d`. `rip` was `0x7ff6239f1489` and is now `0x7ff6239f1490`. The instruction is 7 bytes long (`48 8d 0d ad 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 64, line 86: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff6239f1490 <main+64>:    call   0x7ff6239f2fab <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1495     <main+69>
  rbx 0x7ff623d83490     140695140054160      * r9  0x660070           6684784              * eflags 0x202              [ IF ]
* rcx 0x9b25074          162680948            * r10 0x1                1                      cs     0x33               51
* rdx 0x9b27000          162689024            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff623b0b03d` and is now `0x9b25074`. `rdx` was `0x10000` and is now `0x9b27000`. `r9` was `0x0` and is now `0x660070`. `r10` was `0xba4d16c` and is now `0x1`. `r11` was `0x7ff623c00bdc` and is now `0x1`. `rip` was `0x7ff6239f1490` and is now `0x7ff6239f1495`. The instruction is 5 bytes long (`e8 16 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 64, line 87: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff6239f1495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1497     <main+71>
  rbx 0x7ff623d83490     140695140054160        r9  0x660070           6684784                eflags 0x202              [ IF ]
  rcx 0x9b25074          162680948              r10 0x1                1                      cs     0x33               51
  rdx 0x9b27000          162689024              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6239f1495` and is now `0x7ff6239f1497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 64, line 88: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6239f1497 <main+71>:    je     0x7ff6239f152a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f149d     <main+77>
  rbx 0x7ff623d83490     140695140054160        r9  0x660070           6684784                eflags 0x202              [ IF ]
  rcx 0x9b25074          162680948              r10 0x1                1                      cs     0x33               51
  rdx 0x9b27000          162689024              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6239f1497` and is now `0x7ff6239f149d`. The instruction is 6 bytes long (`0f 84 8d 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 64, line 89: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff6239f149d <main+77>:    call   0x7ff6239f24d0 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14a2     <main+82>
  rbx 0x7ff623d83490     140695140054160        r9  0x660070           6684784                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff623b80e98     140695137947288        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rcx` was `0x9b25074` and is now `0x84`. `rdx` was `0x9b27000` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff623b80e98`. `rip` was `0x7ff6239f149d` and is now `0x7ff6239f14a2`. The instruction is 5 bytes long (`e8 2e 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 64, line 90: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff6239f14a2 <main+82>:    call   0x7ff6239f34aa <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff6239f14a7     <main+87>
  rbx 0x7ff623d83490     140695140054160      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff623d01164     140695139520868        cs     0x33               51
* rdx 0x7ff6239f32a2     140695136318114      * r11 0x7ff623d00fe4     140695139520484        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff6239f32a2`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x660070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff623d01164`. `r11` was `0x7ff623b80e98` and is now `0x7ff623d00fe4`. `rip` was `0x7ff6239f14a2` and is now `0x7ff6239f14a7`. The instruction is 5 bytes long (`e8 03 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 64, line 91: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff6239f14a7 <main+87>:    call   0x7ff6239f2ce0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff6239f14ac     <main+92>
  rbx 0x7ff623d83490     140695140054160      * r9  0x5ffd70           6290800              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x323041484345544f` and is now `0x0`. `rdx` was `0x7ff6239f32a2` and is now `0xffffffff`. `r8` was `0x13` and is now `0x1`. `r9` was `0x80` and is now `0x5ffd70`. `r10` was `0x7ff623d01164` and is now `0xfefefefefefefeff`. `r11` was `0x7ff623d00fe4` and is now `0x8080808080808080`. `rip` was `0x7ff6239f14a7` and is now `0x7ff6239f14ac`. The instruction is 5 bytes long (`e8 34 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 64, line 92: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x7ff6239f14ac <main+92>:    call   0x7ff6239f377b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x1                1                    * rip    0x7ff6239f14b1     <main+97>
  rbx 0x7ff623d83490     140695140054160        r9  0x5ffd70           6290800              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                    * r10 0x9b26e70          162688624              cs     0x33               51
  rdx 0xffffffff         4294967295           * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `r10` was `0xfefefefefefefeff` and is now `0x9b26e70`. `r11` was `0x8080808080808080` and is now `0x15`. `rip` was `0x7ff6239f14ac` and is now `0x7ff6239f14b1`. The instruction is 5 bytes long (`e8 ca 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 64, line 93: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff6239f14b1 <main+97>:    lea    rcx,[rip+0x11ceec]        # 0x7ff623b0e3a4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x1                1                    * rip    0x7ff6239f14b8     <main+104>
  rbx 0x7ff623d83490     140695140054160        r9  0x5ffd70           6290800                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff623b0e3a4     140695137477540        r10 0x9b26e70          162688624              cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff623b0e3a4` goes into `rcx`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff623b0e3a4`. `rip` was `0x7ff6239f14b1` and is now `0x7ff6239f14b8`. The instruction is 7 bytes long (`48 8d 0d ec ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 64, line 94: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x7ff6239f14b8 <main+104>:    call   0x7ff6239f3bd8 <Drop_Body>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x1                1                    * rip    0x7ff6239f14bd     <main.main_Next>
  rbx 0x7ff623d83490     140695140054160        r9  0x5ffd70           6290800              * eflags 0x202              [ IF ]
* rcx 0x9b26246          162685510            * r10 0x998d490          161010832              cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_float = {0x43000000, 0x0, 0x1406, 0xbaadf000}, v2_double = {0x43000000, 0xbaadf00000001406}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x0, 0x0, 0x6, 0x14, 0x0, 0x0, 0x0, 0xf0, 0xad, 0xba}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x1406, 0x0, 0xf000, 0xbaad}, v4_int32 = {0x43000000, 0x0, 0x1406, 0xbaadf000}, v2_int64 = {0x43000000, 0xbaadf00000001406}, uint128 = 0xbaadf000000014060000000043000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x7ff623b0e3a4` and is now `0x9b26246`. `r10` was `0x9b26e70` and is now `0x998d490`. `rip` was `0x7ff6239f14b8` and is now `0x7ff6239f14bd`. The instruction is 5 bytes long (`e8 1b 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 64, line 96: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6239f14bd <main.main_Next>:    call   0x7ff6239f37f5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c2     <main.main_Next+5>
  rbx 0x7ff623d83490     140695140054160      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9b26246` and is now `0x5ffdc0`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x5ffd70` and is now `0x10000`. `r10` was `0x998d490` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff6239f14bd` and is now `0x7ff6239f14c2`. The instruction is 5 bytes long (`e8 33 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 64, line 97: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c4     <main.main_Next+7>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6239f14c2` and is now `0x7ff6239f14c4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 64, line 98: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c4 <main.main_Next+7>:    je     0x7ff6239f152a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c6     <main.main_Next+9>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6239f14c4` and is now `0x7ff6239f14c6`. The instruction is 2 bytes long (`74 64`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 64, line 99: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c6 <main.main_Next+9>:    call   0x7ff6239f355b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14cb     <main.main_Next+14>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x109              265                  * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff623b0b078`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff6239f14c6` and is now `0x7ff6239f14cb`. The instruction is 5 bytes long (`e8 90 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 64, line 100: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14cb <main.main_Next+14>:    call   0x7ff6239f3625 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14d0     <main.main_Next+19>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_double = {0x408aaa8b, 0x0}, v16_int8 = {0x8b, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaa8b, 0x0}, uint128 = 0x408aaa8b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff6239f14cb` and is now `0x7ff6239f14d0`. The instruction is 5 bytes long (`e8 55 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 64, line 101: `movss xmm0, [Player+Body.x]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff6239f14d0 <main.main_Next+19>:    movss  xmm0,DWORD PTR [rip+0x11cecc]        # 0x7ff623b0e3a4 <Player>
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14d8     <main.main_Next+27>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c00000, 0x0, 0x0, 0x0}, v2_double = {0x42c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c00000, 0x0}, uint128 = 0x42c00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a4`. It copies one float, 4 bytes, from the memory at `[Player+Body.x]` into `xmm0`. The number is 96. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6239f14d0` and is now `0x7ff6239f14d8`. The instruction is 8 bytes long (`f3 0f 10 05 cc ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623b0e3a4`: `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 27 of 64, line 102: `addss xmm0, [Move_X]`

*go this way*

```text
(gdb) x/i $rip
=> 0x7ff6239f14d8 <main.main_Next+27>:    addss  xmm0,DWORD PTR [rip+0x317b0c]        # 0x7ff623d08fec <Move_X>
(gdb) x/4xb 0x7ff623d08fec
0x7ff623d08fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14e0     <main.main_Next+35>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623d08fec
0x7ff623d08fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_double = {0x42c8aaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42c8aaab, 0x0}, uint128 = 0x42c8aaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623d08fec`. It calculates with the lowest float of each register: 96 + 4.333333 = 100.3333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6239f14d8` and is now `0x7ff6239f14e0`. The instruction is 8 bytes long (`f3 0f 58 05 0c 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623d08fec`: `ab aa 8a 40`. The lowest byte stands first. Reading does not change them. As a float that is 4.333333.

#### Step 28 of 64, line 103: `movss [Player+Body.x], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6239f14e0 <main.main_Next+35>:    movss  DWORD PTR [rip+0x11cebc],xmm0        # 0x7ff623b0e3a4 <Player>
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14e8     <main.main_Next+43>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0xab    0xaa    0xc8    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_double = {0x42c8aaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42c8aaab, 0x0}, uint128 = 0x42c8aaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Player+Body.x]`. The number is 100.3333.
- **Registers:**  `rip` was `0x7ff6239f14e0` and is now `0x7ff6239f14e8`. The instruction is 8 bytes long (`f3 0f 11 05 bc ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff623b0e3a4` were `00 00 c0 42` and are now `ab aa c8 42`. The lowest byte stands first. As a float that is 100.3333.

#### Step 29 of 64, line 104: `movss xmm0, [Player+Body.y]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff6239f14e8 <main.main_Next+43>:    movss  xmm0,DWORD PTR [rip+0x11ceb8]        # 0x7ff623b0e3a8 <Player+4>
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14f0     <main.main_Next+51>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a8`. It copies one float, 4 bytes, from the memory at `[Player+Body.y]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6239f14e8` and is now `0x7ff6239f14f0`. The instruction is 8 bytes long (`f3 0f 10 05 b8 ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623b0e3a8`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 30 of 64, line 105: `addss xmm0, [Move_Y]`

*go this way*

```text
(gdb) x/i $rip
=> 0x7ff6239f14f0 <main.main_Next+51>:    addss  xmm0,DWORD PTR [rip+0x317af8]        # 0x7ff623d08ff0 <Move_Y>
(gdb) x/4xb 0x7ff623d08ff0
0x7ff623d08ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14f8     <main.main_Next+59>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623d08ff0
0x7ff623d08ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623d08ff0`. It calculates with the lowest float of each register: 192 + 0 = 192. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6239f14f0` and is now `0x7ff6239f14f8`. The instruction is 8 bytes long (`f3 0f 58 05 f8 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623d08ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 31 of 64, line 106: `movss [Player+Body.y], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6239f14f8 <main.main_Next+59>:    movss  DWORD PTR [rip+0x11cea8],xmm0        # 0x7ff623b0e3a8 <Player+4>
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1500     <main.main_Next+67>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Player+Body.y]`. The number is 192.
- **Registers:**  `rip` was `0x7ff6239f14f8` and is now `0x7ff6239f1500`. The instruction is 8 bytes long (`f3 0f 11 05 a8 ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff623b0e3a8`: `00 00 40 43`. The same bytes stood there before, so nothing looks different.

#### Step 32 of 64, line 107: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff6239f1500 <main.main_Next+67>:    call   0x7ff6239f371f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1505     <main.main_Next+72>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rip` was `0x7ff6239f1500` and is now `0x7ff6239f1505`. The instruction is 5 bytes long (`e8 1a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 64, line 108: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6239f1505 <main.main_Next+72>:    call   0x7ff6239f4942 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x45920c0          72949952             * rip    0x7ff6239f150a     <main.main_Next+77>
  rbx 0x7ff623d83490     140695140054160      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x4592180          72950144               r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_double = {0x3f80003c, 0xc2d8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xd8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2d8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d8ab09}, v2_int64 = {0x3f80003c, 0xc2d8ab0900000000}, uint128 = 0xc2d8ab0900000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_double = {0x3f80003c, 0xc2c8ab0900000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9, 0xab, 0xc8, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0xab09, 0xc2c8}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2c8ab09}, v2_int64 = {0x3f80003c, 0xc2c8ab0900000000}, uint128 = 0xc2c8ab0900000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x44` and is now `0x4592180`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x45920c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff6239f1505` and is now `0x7ff6239f150a`. The instruction is 5 bytes long (`e8 38 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 64, line 109: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6239f150a <main.main_Next+77>:    call   0x7ff6239f2d04 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x9980030          160956464            * rip    0x7ff6239f150f     <main.main_Next+82>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x9ba1f30          163192624              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x4592180` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0x9ba1f30`. `r8` was `0x45920c0` and is now `0x9980030`. `rip` was `0x7ff6239f150a` and is now `0x7ff6239f150f`. The instruction is 5 bytes long (`e8 f5 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 64, line 110: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6239f150f <main.main_Next+82>:    call   0x7ff6239f5007 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff623d7b048     140695140020296      * r8  0x9951930          160766256            * rip    0x7ff6239f1514     <main.main_Next+87>
  rbx 0x7ff623d83490     140695140054160      * r9  0x9951930          160766256            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9a03000          161492992              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff623d7b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x9ba1f30` and is now `0x0`. `r8` was `0x9980030` and is now `0x9951930`. `r9` was `0x0` and is now `0x9951930`. `r10` was `0x7ff623b0b078` and is now `0x9a03000`. `rip` was `0x7ff6239f150f` and is now `0x7ff6239f1514`. The instruction is 5 bytes long (`e8 f3 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 64, line 111: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6239f1514 <main.main_Next+87>:    call   0x7ff6239f264d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff623d7b048     140695140020296        r8  0x9951930          160766256            * rip    0x7ff6239f1519     <main.main_Next+92>
  rbx 0x7ff623d83490     140695140054160        r9  0x9951930          160766256              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9a03000          161492992              cs     0x33               51
* rdx 0x7ff623d7b048     140695140020296      * r11 0x7ff623d763f0     140695140000752        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff623d7b048`. `r11` was `0x0` and is now `0x7ff623d763f0`. `rip` was `0x7ff6239f1514` and is now `0x7ff6239f1519`. The instruction is 5 bytes long (`e8 34 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 64, line 112: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6239f1519 <main.main_Next+92>:    call   0x7ff6239f2d19 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x9980030          160956464            * rip    0x7ff6239f151e     <main.main_Next+97>
  rbx 0x7ff623d83490     140695140054160      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x993ad10          160673040            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x0}, v2_double = {0xd08, 0x0}, v16_int8 = {0x8, 0xd, 0x0 <repeats 14 times>}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x0}, v2_int64 = {0xd08, 0x0}, uint128 = 0xd08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff623d7b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff623d7b048` and is now `0x993ad10`. `r8` was `0x9951930` and is now `0x9980030`. `r9` was `0x9951930` and is now `0x1405`. `r10` was `0x9a03000` and is now `0x4`. `r11` was `0x7ff623d763f0` and is now `0x5ff9a0`. `rip` was `0x7ff6239f1519` and is now `0x7ff6239f151e`. The instruction is 5 bytes long (`e8 fb 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 64, line 113: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6239f151e <main.main_Next+97>:    call   0x7ff6239f498e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x4596180          72966528             * rip    0x7ff6239f1523     <main.main_Next+102>
  rbx 0x7ff623d83490     140695140054160      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x4598760          72976224               r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x4598760`. `rdx` was `0x993ad10` and is now `0x5ffe28`. `r8` was `0x9980030` and is now `0x4596180`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff6239f151e` and is now `0x7ff6239f1523`. The instruction is 5 bytes long (`e8 6b 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 64, line 114: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6239f1523 <main.main_Next+102>:    call   0x7ff6239f3834 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6239f1528     <main.main_Next+107>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6ca760           7120736              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x4598760` and is now `0x6ca760`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x4596180` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x0` and is now `0x39e800`. `rip` was `0x7ff6239f1523` and is now `0x7ff6239f1528`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 64, line 115: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6239f1528 <main.main_Next+107>:    jmp    0x7ff6239f14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6239f14bd     <main.main_Next>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x6ca760           7120736                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6239f1528` and is now `0x7ff6239f14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 64, line 96: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6239f14bd <main.main_Next>:    call   0x7ff6239f37f5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c2     <main.main_Next+5>
  rbx 0x7ff623d83490     140695140054160      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6ca760` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x39e800` and is now `0x246`. `rip` was `0x7ff6239f14bd` and is now `0x7ff6239f14c2`. The instruction is 5 bytes long (`e8 33 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 64, line 97: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c4     <main.main_Next+7>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6239f14c2` and is now `0x7ff6239f14c4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 64, line 98: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c4 <main.main_Next+7>:    je     0x7ff6239f152a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14c6     <main.main_Next+9>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6239f14c4` and is now `0x7ff6239f14c6`. The instruction is 2 bytes long (`74 64`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 64, line 99: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14c6 <main.main_Next+9>:    call   0x7ff6239f355b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14cb     <main.main_Next+14>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x109              265                  * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff623b0b078`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff6239f14c6` and is now `0x7ff6239f14cb`. The instruction is 5 bytes long (`e8 90 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 64, line 100: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff6239f14cb <main.main_Next+14>:    call   0x7ff6239f3625 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14d0     <main.main_Next+19>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_double = {0x408aaa8b, 0x0}, v16_int8 = {0x8b, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaa8b, 0x0}, uint128 = 0x408aaa8b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff6239f14cb` and is now `0x7ff6239f14d0`. The instruction is 5 bytes long (`e8 55 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 64, line 101: `movss xmm0, [Player+Body.x]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff6239f14d0 <main.main_Next+19>:    movss  xmm0,DWORD PTR [rip+0x11cecc]        # 0x7ff623b0e3a4 <Player>
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0xab    0xaa    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14d8     <main.main_Next+27>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0xab    0xaa    0xc8    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_double = {0x42c8aaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xc8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42c8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c8aaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42c8aaab, 0x0}, uint128 = 0x42c8aaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a4`. It copies one float, 4 bytes, from the memory at `[Player+Body.x]` into `xmm0`. The number is 100.3333. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6239f14d0` and is now `0x7ff6239f14d8`. The instruction is 8 bytes long (`f3 0f 10 05 cc ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623b0e3a4`: `ab aa c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.3333.

#### Step 47 of 64, line 102: `addss xmm0, [Move_X]`

*go this way*

```text
(gdb) x/i $rip
=> 0x7ff6239f14d8 <main.main_Next+27>:    addss  xmm0,DWORD PTR [rip+0x317b0c]        # 0x7ff623d08fec <Move_X>
(gdb) x/4xb 0x7ff623d08fec
0x7ff623d08fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14e0     <main.main_Next+35>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623d08fec
0x7ff623d08fec <Move_X>:    0xab    0xaa    0x8a    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d15556, 0x0, 0x0, 0x0}, v2_double = {0x42d15556, 0x0}, v16_int8 = {0x56, 0x55, 0xd1, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d15556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d15556, 0x0}, uint128 = 0x42d15556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623d08fec`. It calculates with the lowest float of each register: 100.3333 + 4.333333 = 104.6667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6239f14d8` and is now `0x7ff6239f14e0`. The instruction is 8 bytes long (`f3 0f 58 05 0c 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623d08fec`: `ab aa 8a 40`. The lowest byte stands first. Reading does not change them. As a float that is 4.333333.

#### Step 48 of 64, line 103: `movss [Player+Body.x], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6239f14e0 <main.main_Next+35>:    movss  DWORD PTR [rip+0x11cebc],xmm0        # 0x7ff623b0e3a4 <Player>
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0xab    0xaa    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14e8     <main.main_Next+43>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a4
0x7ff623b0e3a4 <Player>:    0x56    0x55    0xd1    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d15556, 0x0, 0x0, 0x0}, v2_double = {0x42d15556, 0x0}, v16_int8 = {0x56, 0x55, 0xd1, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d15556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d15556, 0x0}, uint128 = 0x42d15556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Player+Body.x]`. The number is 104.6667.
- **Registers:**  `rip` was `0x7ff6239f14e0` and is now `0x7ff6239f14e8`. The instruction is 8 bytes long (`f3 0f 11 05 bc ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff623b0e3a4` were `ab aa c8 42` and are now `56 55 d1 42`. The lowest byte stands first. As a float that is 104.6667.

#### Step 49 of 64, line 104: `movss xmm0, [Player+Body.y]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff6239f14e8 <main.main_Next+43>:    movss  xmm0,DWORD PTR [rip+0x11ceb8]        # 0x7ff623b0e3a8 <Player+4>
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14f0     <main.main_Next+51>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a8`. It copies one float, 4 bytes, from the memory at `[Player+Body.y]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6239f14e8` and is now `0x7ff6239f14f0`. The instruction is 8 bytes long (`f3 0f 10 05 b8 ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623b0e3a8`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 50 of 64, line 105: `addss xmm0, [Move_Y]`

*go this way*

```text
(gdb) x/i $rip
=> 0x7ff6239f14f0 <main.main_Next+51>:    addss  xmm0,DWORD PTR [rip+0x317af8]        # 0x7ff623d08ff0 <Move_Y>
(gdb) x/4xb 0x7ff623d08ff0
0x7ff623d08ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f14f8     <main.main_Next+59>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623d08ff0
0x7ff623d08ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623d08ff0`. It calculates with the lowest float of each register: 192 + 0 = 192. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6239f14f0` and is now `0x7ff6239f14f8`. The instruction is 8 bytes long (`f3 0f 58 05 f8 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff623d08ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 51 of 64, line 106: `movss [Player+Body.y], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6239f14f8 <main.main_Next+59>:    movss  DWORD PTR [rip+0x11cea8],xmm0        # 0x7ff623b0e3a8 <Player+4>
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1500     <main.main_Next+67>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) x/4xb 0x7ff623b0e3a8
0x7ff623b0e3a8 <Player+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff623b0e3a8`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Player+Body.y]`. The number is 192.
- **Registers:**  `rip` was `0x7ff6239f14f8` and is now `0x7ff6239f1500`. The instruction is 8 bytes long (`f3 0f 11 05 a8 ce 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff623b0e3a8`: `00 00 40 43`. The same bytes stood there before, so nothing looks different.

#### Step 52 of 64, line 107: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff6239f1500 <main.main_Next+67>:    call   0x7ff6239f371f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1505     <main.main_Next+72>
  rbx 0x7ff623d83490     140695140054160        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x44               68                     r10 0x7ff623b0b078     140695137464440        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rip` was `0x7ff6239f1500` and is now `0x7ff6239f1505`. The instruction is 5 bytes long (`e8 1a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 64, line 108: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6239f1505 <main.main_Next+72>:    call   0x7ff6239f4942 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x4596180          72966528             * rip    0x7ff6239f150a     <main.main_Next+77>
  rbx 0x7ff623d83490     140695140054160      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x4596240          72966720               r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_double = {0x3f80003c, 0xc2e155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xe1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2e1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2e155b8}, v2_int64 = {0x3f80003c, 0xc2e155b800000000}, uint128 = 0xc2e155b800000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_double = {0x3f80003c, 0xc2d155b800000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xb8, 0x55, 0xd1, 0xc2}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x55b8, 0xc2d1}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc2d155b8}, v2_int64 = {0x3f80003c, 0xc2d155b800000000}, uint128 = 0xc2d155b800000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x44` and is now `0x4596240`. `rdx` was `0x44` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x4596180`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff6239f1505` and is now `0x7ff6239f150a`. The instruction is 5 bytes long (`e8 38 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 64, line 109: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6239f150a <main.main_Next+77>:    call   0x7ff6239f2d04 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x9980030          160956464            * rip    0x7ff6239f150f     <main.main_Next+82>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff623b0b078     140695137464440        cs     0x33               51
* rdx 0x9ba1f30          163192624              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x4596240` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0x9ba1f30`. `r8` was `0x4596180` and is now `0x9980030`. `rip` was `0x7ff6239f150a` and is now `0x7ff6239f150f`. The instruction is 5 bytes long (`e8 f5 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 64, line 110: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6239f150f <main.main_Next+82>:    call   0x7ff6239f5007 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff623d7b048     140695140020296      * r8  0x9951930          160766256            * rip    0x7ff6239f1514     <main.main_Next+87>
  rbx 0x7ff623d83490     140695140054160      * r9  0x9951930          160766256            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9a03000          161492992              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff623d7b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x9ba1f30` and is now `0x0`. `r8` was `0x9980030` and is now `0x9951930`. `r9` was `0x0` and is now `0x9951930`. `r10` was `0x7ff623b0b078` and is now `0x9a03000`. `rip` was `0x7ff6239f150f` and is now `0x7ff6239f1514`. The instruction is 5 bytes long (`e8 f3 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 64, line 111: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6239f1514 <main.main_Next+87>:    call   0x7ff6239f264d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff623d7b048     140695140020296        r8  0x9951930          160766256            * rip    0x7ff6239f1519     <main.main_Next+92>
  rbx 0x7ff623d83490     140695140054160        r9  0x9951930          160766256              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9a03000          161492992              cs     0x33               51
* rdx 0x7ff623d7b048     140695140020296      * r11 0x7ff623d763f0     140695140000752        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff623d7b048`. `r11` was `0x0` and is now `0x7ff623d763f0`. `rip` was `0x7ff6239f1514` and is now `0x7ff6239f1519`. The instruction is 5 bytes long (`e8 34 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 64, line 112: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6239f1519 <main.main_Next+92>:    call   0x7ff6239f2d19 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x9980030          160956464            * rip    0x7ff6239f151e     <main.main_Next+97>
  rbx 0x7ff623d83490     140695140054160      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x993ad10          160673040            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x7ffd}, v2_double = {0xd08, 0x7ffd00000000}, v16_int8 = {0x8, 0xd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xd08, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000d08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff623d7b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff623d7b048` and is now `0x993ad10`. `r8` was `0x9951930` and is now `0x9980030`. `r9` was `0x9951930` and is now `0x1405`. `r10` was `0x9a03000` and is now `0x4`. `r11` was `0x7ff623d763f0` and is now `0x5ff9a0`. `rip` was `0x7ff6239f1519` and is now `0x7ff6239f151e`. The instruction is 5 bytes long (`e8 fb 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 64, line 113: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6239f151e <main.main_Next+97>:    call   0x7ff6239f498e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x45920c0          72949952             * rip    0x7ff6239f1523     <main.main_Next+102>
  rbx 0x7ff623d83490     140695140054160      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x45946a0          72959648               r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x45946a0`. `rdx` was `0x993ad10` and is now `0x5ffe28`. `r8` was `0x9980030` and is now `0x45920c0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff6239f151e` and is now `0x7ff6239f1523`. The instruction is 5 bytes long (`e8 6b 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 64, line 114: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6239f1523 <main.main_Next+102>:    call   0x7ff6239f3834 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6239f1528     <main.main_Next+107>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6ca760           7120736              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x9ed8, 0x1259, 0xe6a0, 0x3ff2, 0x9ed8, 0x1259, 0xe6a0, 0x3ff2}, v8_half = {0x9ed8, 0x1259, 0xe6a0, 0x3ff2, 0x9ed8, 0x1259, 0xe6a0, 0x3ff2}, v4_float = {0x12599ed8, 0x3ff2e6a0, 0x12599ed8, 0x3ff2e6a0}, v2_double = {0x3ff2e6a012599ed8, 0x3ff2e6a012599ed8}, v16_int8 = {0xd8, 0x9e, 0x59, 0x12, 0xa0, 0xe6, 0xf2, 0x3f, 0xd8, 0x9e, 0x59, 0x12, 0xa0, 0xe6, 0xf2, 0x3f}, v8_int16 = {0x9ed8, 0x1259, 0xe6a0, 0x3ff2, 0x9ed8, 0x1259, 0xe6a0, 0x3ff2}, v4_int32 = {0x12599ed8, 0x3ff2e6a0, 0x12599ed8, 0x3ff2e6a0}, v2_int64 = {0x3ff2e6a012599ed8, 0x3ff2e6a012599ed8}, uint128 = 0x3ff2e6a012599ed83ff2e6a012599ed8}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5de0, 0x28d3, 0xdfc9, 0x3fb6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5de0, 0x28d3, 0xdfc9, 0x3fb6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28d35de0, 0x3fb6dfc9, 0x0, 0x0}, v2_double = {0x3fb6dfc928d35de0, 0x0}, v16_int8 = {0xe0, 0x5d, 0xd3, 0x28, 0xc9, 0xdf, 0xb6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5de0, 0x28d3, 0xdfc9, 0x3fb6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28d35de0, 0x3fb6dfc9, 0x0, 0x0}, v2_int64 = {0x3fb6dfc928d35de0, 0x0}, uint128 = 0x3fb6dfc928d35de0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x45946a0` and is now `0x6ca760`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x45920c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x39e800`. `rip` was `0x7ff6239f1523` and is now `0x7ff6239f1528`. The instruction is 5 bytes long (`e8 0c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 64, line 115: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6239f1528 <main.main_Next+107>:    jmp    0x7ff6239f14bd <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6239f14bd     <main.main_Next>
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x6ca760           7120736                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6239f1528` and is now `0x7ff6239f14bd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+116
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+218
(gdb) continue
```

#### Step 61 of 64, line 117: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6239f152a <main.main_Close>:    call   0x7ff6239f3842 <Close_Screen>
(gdb) nexti
[Thread 24940.0x3094 exited with code 0]
[Thread 24940.0xef4 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f152f     <main.main_Pop_Regi…
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff623b24aa3     140695137569443        cs     0x33               51
* rdx 0x7ff623b24aa3     140695137569443      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6ca760` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff623b24aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x3d` and is now `0x7ff623b24aa3`. `r11` was `0x39e800` and is now `0x246`. `rip` was `0x7ff6239f152a` and is now `0x7ff6239f152f`. The instruction is 5 bytes long (`e8 13 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 64, line 119: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6239f152f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1531     <main.main_Pop_Regi…
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff623b24aa3     140695137569443        cs     0x33               51
  rdx 0x7ff623b24aa3     140695137569443        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff623d83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff623d83490
0x5ffe80:    0x0000000000000001    0x00007ff6239f10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6239f152f` and is now `0x7ff6239f1531`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 64, line 120: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6239f1531 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f1535     <main.main_Pop_Regi…
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff623b24aa3     140695137569443        cs     0x33               51
  rdx 0x7ff623b24aa3     140695137569443        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6239f10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff623b08140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6239f1531` and is now `0x7ff6239f1535`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 64, line 121: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6239f1535 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6239f10c9     <__tmainCRTStartup+…
  rbx 0x7ff623d83490     140695140054160        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff623b24aa3     140695137569443        cs     0x33               51
  rdx 0x7ff623b24aa3     140695137569443        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668c80           6720640                es     0x2b               43
  rbp 0x7ff623d83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x668810           6719504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff623b08140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6239f10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6239f1535` and is now `0x7ff6239f10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9f 23 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## More Programs

The extra book [60-walk.pdf](../textbook/steps/60-walk.pdf) shows the steps of the other programs of this chapter, too: `bob` (84), `broken` (63), `compass` (899), `duck` (526), `fixed` (64), `run` (84).

[Back to Week 86](WEEK086.md)
