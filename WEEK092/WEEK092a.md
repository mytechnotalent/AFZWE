# Week 92a: Every Line and Every Step in GDB

This is the second notebook of [Week 92](WEEK092.md), *A Weapon: Aiming with Two Products*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `shoot.asm`: the source code

```nasm
;
; FILE: shoot.asm
;
; DESCRIPTION:
; The player holds a weapon and shoots.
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
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Weapon", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
My_Place:
  dd        700.0, 440.0                                        ; X and Y of the start
My_Angle:
  dd        0.0                                                 ; it looks there

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map and shoots.
;
; @details The enemies don't notice it yet.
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
  call      Load_Things                                         ; put things in place
  call      Load_Weapons                                        ; load the weapons
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       rax, [My_Place]                                     ; load X and Y at once
  mov       [Player+Body.x], rax                                ; stand there
  mov       eax, [My_Angle]                                     ; load the angle
  mov       [Player+Body.angle], eax                            ; look there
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
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
  call      Step_Weapon                                         ; choose and shoot
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Draw_Weapon                                         ; the weapon in the hand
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
| 19       | `extern Draw_Things`            | `Draw_Things` is not in this file. The linker finds it in another file. |
| 20       | `extern Draw_Walls`             | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 21       | `extern Draw_Weapon`            | `Draw_Weapon` is not in this file. The linker finds it in another file. |
| 22       | `extern Drop_Body`              | `Drop_Body` is not in this file. The linker finds it in another file. |
| 23       | `extern Fall_Body`              | `Fall_Body` is not in this file. The linker finds it in another file. |
| 24       | `extern IsKeyPressed`           | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 25       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 27       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 28       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 29       | `extern Load_Things`            | `Load_Things` is not in this file. The linker finds it in another file. |
| 30       | `extern Load_Weapons`           | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 31       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 32       | `extern Move_Body`              | `Move_Body` is not in this file. The linker finds it in another file. |
| 33       | `extern Move_Doors`             | `Move_Doors` is not in this file. The linker finds it in another file. |
| 34       | `extern Move_X`                 | `Move_X` is not in this file. The linker finds it in a library. |
| 35       | `extern Move_Y`                 | `Move_Y` is not in this file. The linker finds it in a library. |
| 36       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 37       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 38       | `extern Place_Player`           | `Place_Player` is not in this file. The linker finds it in another file. |
| 39       | `extern Player`                 | `Player` is not in this file. The linker finds it in a library. |
| 40       | `extern Reset_Weapon`           | `Reset_Weapon` is not in this file. The linker finds it in another file. |
| 41       | `extern Set_Eye`                | `Set_Eye` is not in this file. The linker finds it in another file. |
| 42       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 43       | `extern Start_Light`            | `Start_Light` is not in this file. The linker finds it in another file. |
| 44       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 45       | `extern Step_Things`            | `Step_Things` is not in this file. The linker finds it in another file. |
| 46       | `extern Step_Weapon`            | `Step_Weapon` is not in this file. The linker finds it in another file. |
| 47       | `extern Stop_Light`             | `Stop_Light` is not in this file. The linker finds it in another file. |
| 48       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 49       | `extern Turn_Player`            | `Turn_Player` is not in this file. The linker finds it in another file. |
| 50       | `extern Use_Hand`               | `Use_Hand` is not in this file. The linker finds it in another file. |
| 51       | `extern Walk_Player`            | `Walk_Player` is not in this file. The linker finds it in another file. |
| 53       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 59       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 60       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 61       | `db "Weapon", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 62       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 63       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 64       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 65       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 66       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 67       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 68       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 69       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 70       | `My_Place:`                     | A name for the memory that follows. In the code, `My_Place` is the address of its first byte, and `[My_Place]` is what lies there. |
| 71       | `dd 700.0, 440.0`               | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 72       | `My_Angle:`                     | A name for the memory that follows. In the code, `My_Angle` is the address of its first byte, and `[My_Angle]` is what lies there. |
| 73       | `dd 0.0`                        | It writes a number into memory. `dd` means 4 bytes for each number. |
| 79       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 89       | `main:`                         | The function `main` begins here. What it does: Walks through the map and shoots. |
| 90       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 91       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 92       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 94       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 96       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 98       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 100      | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 101      | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 102      | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 103      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 104      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 105      | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 106      | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 107      | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 108      | `call Load_Things`              | It calls the function `Load_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Things`. When `Load_Things` is done, its `ret` comes back to the next line. What `Load_Things` does: Puts all things in their places. |
| 109      | `call Load_Weapons`             | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 110      | `call Reset_Weapon`             | It calls the function `Reset_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Reset_Weapon`. When `Reset_Weapon` is done, its `ret` comes back to the next line. What `Reset_Weapon` does: Gives the player a new start. |
| 111      | `call Place_Player`             | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 112      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 113      | `call Drop_Body`                | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 114      | `mov rax, [My_Place]`           | It goes to the memory at the place that is called `My_Place`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 115      | `mov [Player+Body.x], rax`      | It copies the number in `rax` into the memory at the address of `Player` plus the distance of the field `Body.x` (8 bytes). The old number there is gone. No flag changes. |
| 116      | `mov eax, [My_Angle]`           | It goes to the memory at the place that is called `My_Angle`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 117      | `mov [Player+Body.angle], eax`  | It copies the number in `eax` into the memory at the address of `Player` plus the distance of the field `Body.angle` (4 bytes). The old number there is gone. No flag changes. |
| 118      | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 119      | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 120      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 121      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 122      | `call Turn_Player`              | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 123      | `call Walk_Player`              | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 124      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 125      | `movss xmm0, [Move_X]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 126      | `movss xmm1, [Move_Y]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 127      | `call Move_Body`                | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 128      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `call Fall_Body`                | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 130      | `mov ecx, 'E'`                  | It puts the letter E (code 69) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 131      | `call IsKeyPressed`             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 132      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 133      | `jz .main_Doors`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Doors`. If no, it simply goes on with the next line. |
| 134      | `call Use_Hand`                 | It calls the function `Use_Hand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Use_Hand`. When `Use_Hand` is done, its `ret` comes back to the next line. What `Use_Hand` does: Uses what is in front of us. |
| 135      | `.main_Doors:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Doors`. |
| 136      | `call Move_Doors`               | It calls the function `Move_Doors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Doors`. When `Move_Doors` is done, its `ret` comes back to the next line. What `Move_Doors` does: Moves all doors and lifts. |
| 137      | `call Step_Weapon`              | It calls the function `Step_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Weapon`. When `Step_Weapon` is done, its `ret` comes back to the next line. What `Step_Weapon` does: Reads the keys of the weapon. |
| 138      | `call Step_Things`              | It calls the function `Step_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Things`. When `Step_Things` is done, its `ret` comes back to the next line. What `Step_Things` does: Runs all items and effects. |
| 139      | `call Set_Eye`                  | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 140      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 141      | `call Start_Light`              | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 142      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 143      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 144      | `call Draw_Things`              | It calls the function `Draw_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Things`. When `Draw_Things` is done, its `ret` comes back to the next line. What `Draw_Things` does: Draws all things. |
| 145      | `call Stop_Light`               | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 146      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 147      | `call Draw_Weapon`              | It calls the function `Draw_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Weapon`. When `Draw_Weapon` is done, its `ret` comes back to the next line. What `Draw_Weapon` does: Draws the weapon in the hand. |
| 148      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 149      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 150      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 151      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 152      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 153      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 154      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 155      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `shoot` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK092
PS> ..\engine\build.ps1 shoot
Built: shoot.exe
PS> gdb -q .\shoot.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff720821450 in main ()
(gdb) x/i $rip
=> 0x7ff720821450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 92 shoot
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 674, line 91: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff720821450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff720bb35d0     140699382789584        r8  0x6efb40           7273280              * rip    0x7ff720821454     <main+4>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6e9f08           7249672                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5579250567e8     93978800515048         cs     0x33               51
  rdx 0x6e8db0           7245232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff720821450` and is now `0x7ff720821454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 674, line 92: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff720821454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff72093b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff720bb35d0     140699382789584        r8  0x6efb40           7273280              * rip    0x7ff72082145b     <main+11>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6e9f08           7249672                eflags 0x206              [ PF IF ]
* rcx 0x7ff72093b000     140699380199424        r10 0x5579250567e8     93978800515048         cs     0x33               51
  rdx 0x6e8db0           7245232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff72093b000`. `rip` was `0x7ff720821454` and is now `0x7ff72082145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 674, line 93: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff72082145b <main+11>:    call   0x7ff720823820 <Open_Screen>
(gdb) nexti
[New Thread 6624.0x5eb0]
[New Thread 6624.0x620c]
[New Thread 6624.0x64f0]
[New Thread 6624.0x5974]
[Thread 6624.0x5974 exited with code 0]
[New Thread 6624.0x63bc]
[New Thread 6624.0x4bec]
[New Thread 6624.0x4f40]
[New Thread 6624.0x527c]
[Thread 6624.0x527c exited with code 0]
[Thread 6624.0x63bc exited with code 1]
[New Thread 6624.0x6bf8]
[New Thread 6624.0x5094]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff720821460     <main+16>
  rbx 0x7ff720bb3490     140699382789264      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x36, 0x34, 0x2d, 0x77, 0x65, 0x61, 0x70, 0x6f}, v8_half = {0x36, 0x34, 0x2d, 0x77, 0x65, 0x61, 0x70, 0x6f}, v4_float = {0x340036, 0x77002d, 0x610065, 0x6f0070}, v2_double = {0x77002d00340036, 0x6f007000610065}, v16_int8 = {0x36, 0x0, 0x34, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x65, 0x0, 0x61, 0x0, 0x70, 0x0, 0x6f, 0x0}, v8_int16 = {0x36, 0x34, 0x2d, 0x77, 0x65, 0x61, 0x70, 0x6f}, v4_int32 = {0x340036, 0x77002d, 0x610065, 0x6f0070}, v2_int64 = {0x77002d00340036, 0x6f007000610065}, uint128 = 0x6f0070006100650077002d00340036}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff720bb35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff72093b000` and is now `0x3c`. `rdx` was `0x6e8db0` and is now `0x71c18690`. `r8` was `0x6efb40` and is now `0xe3830d20`. `r9` was `0x6e9f08` and is now `0xbeeb8da01859f727`. `r10` was `0x5579250567e8` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff72082145b` and is now `0x7ff720821460`. The instruction is 5 bytes long (`e8 c0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 674, line 94: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff720821460 <main+16>:    lea    rcx,[rip+0x119ba0]        # 0x7ff72093b007 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff720821467     <main+23>
  rbx 0x7ff720bb3490     140699382789264        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff72093b007     140699380199431        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093b007` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff72093b007`. `rip` was `0x7ff720821460` and is now `0x7ff720821467`. The instruction is 7 bytes long (`48 8d 0d a0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 674, line 95: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff720821467 <main+23>:    call   0x7ff720824adc <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082146c     <main+28>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xccff461          214955105            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff72093b007` and is now `0xccff461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff720821467` and is now `0x7ff72082146c`. The instruction is 5 bytes long (`e8 70 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 674, line 96: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff72082146c <main+28>:    lea    rcx,[rip+0x119baa]        # 0x7ff72093b01d <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821473     <main+35>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff72093b01d     140699380199453        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093b01d` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xccff461` and is now `0x7ff72093b01d`. `rip` was `0x7ff72082146c` and is now `0x7ff720821473`. The instruction is 7 bytes long (`48 8d 0d aa 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 674, line 97: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff720821473 <main+35>:    call   0x7ff720824adc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821478     <main+40>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11159914         286628116              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff72093b01d` and is now `0x11159914`. `rip` was `0x7ff720821473` and is now `0x7ff720821478`. The instruction is 5 bytes long (`e8 64 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 674, line 98: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff720821478 <main+40>:    lea    rcx,[rip+0x119baf]        # 0x7ff72093b02e <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082147f     <main+47>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff72093b02e     140699380199470        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093b02e` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x11159914` and is now `0x7ff72093b02e`. `rip` was `0x7ff720821478` and is now `0x7ff72082147f`. The instruction is 7 bytes long (`48 8d 0d af 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 674, line 99: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff72082147f <main+47>:    call   0x7ff720824adc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821484     <main+52>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9711f38          158408504            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff72093b02e` and is now `0x9711f38`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff72082147f` and is now `0x7ff720821484`. The instruction is 5 bytes long (`e8 58 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 674, line 100: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff720821484 <main+52>:    call   0x7ff7208230a0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821489     <main+57>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba2f16c          195228012              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff720a30bdc     140699381205980        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9711f38` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba2f16c`. `r11` was `0x0` and is now `0x7ff720a30bdc`. `rip` was `0x7ff720821484` and is now `0x7ff720821489`. The instruction is 5 bytes long (`e8 17 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 674, line 101: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff720821489 <main+57>:    lea    rcx,[rip+0x119baf]        # 0x7ff72093b03f <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821490     <main+64>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff72093b03f     140699380199487        r10 0xba2f16c          195228012              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff720a30bdc     140699381205980        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093b03f` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff72093b03f`. `rip` was `0x7ff720821489` and is now `0x7ff720821490`. The instruction is 7 bytes long (`48 8d 0d af 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 674, line 102: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff720821490 <main+64>:    call   0x7ff720822ffb <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821495     <main+69>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x6e0070           7209072              * eflags 0x202              [ IF ]
* rcx 0x9710174          158400884            * r10 0x1                1                      cs     0x33               51
* rdx 0x95be090          157016208            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff72093b03f` and is now `0x9710174`. `rdx` was `0x10000` and is now `0x95be090`. `r9` was `0x0` and is now `0x6e0070`. `r10` was `0xba2f16c` and is now `0x1`. `r11` was `0x7ff720a30bdc` and is now `0x1`. `rip` was `0x7ff720821490` and is now `0x7ff720821495`. The instruction is 5 bytes long (`e8 66 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 674, line 103: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff720821495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821497     <main+71>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x9710174          158400884              r10 0x1                1                      cs     0x33               51
  rdx 0x95be090          157016208              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff720821495` and is now `0x7ff720821497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 674, line 104: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff720821497 <main+71>:    je     0x7ff72082157e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082149d     <main+77>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x9710174          158400884              r10 0x1                1                      cs     0x33               51
  rdx 0x95be090          157016208              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff720821497` and is now `0x7ff72082149d`. The instruction is 6 bytes long (`0f 84 e1 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 674, line 105: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff72082149d <main+77>:    call   0x7ff720822520 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214a2     <main+82>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff7209b0e98     140699380682392        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rcx` was `0x9710174` and is now `0x84`. `rdx` was `0x95be090` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff7209b0e98`. `rip` was `0x7ff72082149d` and is now `0x7ff7208214a2`. The instruction is 5 bytes long (`e8 7e 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 674, line 106: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff7208214a2 <main+82>:    call   0x7ff7208234fa <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff7208214a7     <main+87>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff720b31164     140699382255972        cs     0x33               51
* rdx 0x7ff7208232f2     140699379053298      * r11 0x7ff720b30fe4     140699382255588        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff7208232f2`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x6e0070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff720b31164`. `r11` was `0x7ff7209b0e98` and is now `0x7ff720b30fe4`. `rip` was `0x7ff7208214a2` and is now `0x7ff7208214a7`. The instruction is 5 bytes long (`e8 53 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 674, line 107: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff7208214a7 <main+87>:    call   0x7ff720822d30 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff7208214ac     <main+92>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x5ffd70           6290800              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x323041484345544f` and is now `0x0`. `rdx` was `0x7ff7208232f2` and is now `0xffffffff`. `r8` was `0x13` and is now `0x1`. `r9` was `0x80` and is now `0x5ffd70`. `r10` was `0x7ff720b31164` and is now `0xfefefefefefefeff`. `r11` was `0x7ff720b30fe4` and is now `0x8080808080808080`. `rip` was `0x7ff7208214a7` and is now `0x7ff7208214ac`. The instruction is 5 bytes long (`e8 84 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 674, line 108: `call Load_Things`

*put things in place*

```text
(gdb) x/i $rip
=> 0x7ff7208214ac <main+92>:    call   0x7ff720823fc9 <Load_Things>
(gdb) nexti
(gdb) info registers
* rax 0x9f               159                  * r8  0xffffffff         4294967295           * rip    0x7ff7208214b1     <main+97>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x9f               159                  * eflags 0x202              [ IF ]
* rcx 0xe                14                   * r10 0x7ff720b43ed8     140699382333144        cs     0x33               51
* rdx 0x2                2                    * r11 0xffffffff         4294967295             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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

- **What:** It calls a function that we did not write: `Load_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x9f`. `rcx` was `0x0` and is now `0xe`. `rdx` was `0xffffffff` and is now `0x2`. `r8` was `0x1` and is now `0xffffffff`. `r9` was `0x5ffd70` and is now `0x9f`. `r10` was `0xfefefefefefefeff` and is now `0x7ff720b43ed8`. `r11` was `0x8080808080808080` and is now `0xffffffff`. `rip` was `0x7ff7208214ac` and is now `0x7ff7208214b1`. The instruction is 5 bytes long (`e8 18 2b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 674, line 109: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x7ff7208214b1 <main+97>:    call   0x7ff72082522b <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r8  0xab               171                  * rip    0x7ff7208214b6     <main+102>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x6c               108                  * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7                7                      cs     0x33               51
* rdx 0x7ff720953d50     140699380301136      * r11 0x7ff720ba66f8     140699382736632        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9f` and is now `0x100000000`. `rcx` was `0xe` and is now `0x3`. `rdx` was `0x2` and is now `0x7ff720953d50`. `r8` was `0xffffffff` and is now `0xab`. `r9` was `0x9f` and is now `0x6c`. `r10` was `0x7ff720b43ed8` and is now `0x7`. `r11` was `0xffffffff` and is now `0x7ff720ba66f8`. `rip` was `0x7ff7208214b1` and is now `0x7ff7208214b6`. The instruction is 5 bytes long (`e8 75 3d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 674, line 110: `call Reset_Weapon`

*one pistol*

```text
(gdb) x/i $rip
=> 0x7ff7208214b6 <main+102>:    call   0x7ff7208257c8 <Reset_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x100000000        4294967296             r8  0xab               171                  * rip    0x7ff7208214bb     <main+107>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7                7                      cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x7ff720ba66f8     140699382736632        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Reset_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7208214b6` and is now `0x7ff7208214bb`. The instruction is 5 bytes long (`e8 0d 43 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 674, line 111: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x7ff7208214bb <main+107>:    call   0x7ff7208237cb <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0xab               171                  * rip    0x7ff7208214c0     <main+112>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                  * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                    * r10 0x95bdf00          157015808              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136      * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x1`. `r10` was `0x7` and is now `0x95bdf00`. `r11` was `0x7ff720ba66f8` and is now `0x15`. `rip` was `0x7ff7208214bb` and is now `0x7ff7208214c0`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 674, line 112: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7208214c0 <main+112>:    lea    rcx,[rip+0x11ceed]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xab               171                  * rip    0x7ff7208214c7     <main+119>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff72093e3b4     140699380212660        r10 0x95bdf00          157015808              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff72093e3b4`. `rip` was `0x7ff7208214c0` and is now `0x7ff7208214c7`. The instruction is 7 bytes long (`48 8d 0d ed ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 674, line 113: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x7ff7208214c7 <main+119>:    call   0x7ff720823c28 <Drop_Body>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xab               171                  * rip    0x7ff7208214cc     <main+124>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                  * eflags 0x202              [ IF ]
* rcx 0x9711346          158405446            * r10 0xa9a62a0          177889952              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x7ff72093e3b4` and is now `0x9711346`. `r10` was `0x95bdf00` and is now `0xa9a62a0`. `rip` was `0x7ff7208214c7` and is now `0x7ff7208214cc`. The instruction is 5 bytes long (`e8 5c 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 674, line 114: `mov rax, [My_Place]`

*load X and Y at once*

```text
(gdb) x/i $rip
=> 0x7ff7208214cc <main+124>:    mov    rax,QWORD PTR [rip+0x119b72]        # 0x7ff72093b045 <My_Place>
(gdb) x/8xb 0x7ff72093b045
0x7ff72093b045 <My_Place>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43dc0000442f0000 4889783296561446912    r8  0xab               171                  * rip    0x7ff7208214d3     <main+131>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x9711346          158405446              r10 0xa9a62a0          177889952              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/8xb 0x7ff72093b045
0x7ff72093b045 <My_Place>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff72093b045`. That is the place that we call `My_Place`. It copies 8 bytes from the memory at `[My_Place]` into `rax`. The number is `0x43dc0000442f0000`. Before, `rax` held `0`. That old number is gone now. The memory at `[My_Place]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x43dc0000442f0000`. `rip` was `0x7ff7208214cc` and is now `0x7ff7208214d3`. The instruction is 7 bytes long (`48 8b 05 72 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff72093b045` (`My_Place`): `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43dc0000442f0000`.

#### Step 25 of 674, line 115: `mov [Player+Body.x], rax`

*stand there*

```text
(gdb) x/i $rip
=> 0x7ff7208214d3 <main+131>:    mov    QWORD PTR [rip+0x11ceda],rax        # 0x7ff72093e3b4 <Player>
(gdb) x/8xb 0x7ff72093e3b4
0x7ff72093e3b4 <Player>:    0x00    0x00    0xc0    0x42    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43dc0000442f0000 4889783296561446912    r8  0xab               171                  * rip    0x7ff7208214da     <main+138>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x9711346          158405446              r10 0xa9a62a0          177889952              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/8xb 0x7ff72093e3b4
0x7ff72093e3b4 <Player>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff72093e3b4`. It copies 8 bytes from `rax` into the memory at `[Player+Body.x]`. The number is `0x43dc0000442f0000`. Before, the memory at `[Player+Body.x]` held `0x4340000042c00000`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7208214d3` and is now `0x7ff7208214da`. The instruction is 7 bytes long (`48 89 05 da ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff72093e3b4` were `00 00 c0 42 00 00 40 43` and are now `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. As a number that is `0x43dc0000442f0000`.

#### Step 26 of 674, line 116: `mov eax, [My_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff7208214da <main+138>:    mov    eax,DWORD PTR [rip+0x119b6d]        # 0x7ff72093b04d <My_Angle>
(gdb) x/4xb 0x7ff72093b04d
0x7ff72093b04d <My_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0xab               171                  * rip    0x7ff7208214e0     <main+144>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x9711346          158405446              r10 0xa9a62a0          177889952              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff72093b04d
0x7ff72093b04d <My_Angle>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff72093b04d`. That is the place that we call `My_Angle`. It copies 4 bytes from the memory at `[My_Angle]` into `eax`. The number is `0`. Before, `eax` held `0x442f0000`. That old number is gone now. The memory at `[My_Angle]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x43dc0000442f0000` and is now `0x0`. `rip` was `0x7ff7208214da` and is now `0x7ff7208214e0`. The instruction is 6 bytes long (`8b 05 6d 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff72093b04d` (`My_Angle`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 674, line 117: `mov [Player+Body.angle], eax`

*look there*

```text
(gdb) x/i $rip
=> 0x7ff7208214e0 <main+144>:    mov    DWORD PTR [rip+0x11ceda],eax        # 0x7ff72093e3c0 <Player+12>
(gdb) x/4xb 0x7ff72093e3c0
0x7ff72093e3c0 <Player+12>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xab               171                  * rip    0x7ff7208214e6     <main.main_Next>
  rbx 0x7ff720bb3490     140699382789264        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x9711346          158405446              r10 0xa9a62a0          177889952              cs     0x33               51
  rdx 0x7ff720953d50     140699380301136        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff72093e3c0
0x7ff72093e3c0 <Player+12>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff72093e3c0`. It copies 4 bytes from `eax` into the memory at `[Player+Body.angle]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7208214e0` and is now `0x7ff7208214e6`. The instruction is 6 bytes long (`89 05 da ce 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff72093e3c0`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7208214e6 <main.main_Next>:    call   0x7ff720823845 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214eb     <main.main_Next+5>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9711346` and is now `0x5ffdc0`. `rdx` was `0x7ff720953d50` and is now `0x0`. `r8` was `0xab` and is now `0x7ffffffffffffffc`. `r9` was `0x6c` and is now `0x10000`. `r10` was `0xa9a62a0` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff7208214e6` and is now `0x7ff7208214eb`. The instruction is 5 bytes long (`e8 5a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7208214eb <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214ed     <main.main_Next+7>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7208214eb` and is now `0x7ff7208214ed`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7208214ed <main.main_Next+7>:    je     0x7ff72082157e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f3     <main.main_Next+13>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7208214ed` and is now `0x7ff7208214f3`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f3 <main.main_Next+13>:    call   0x7ff7208235ab <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f8     <main.main_Next+18>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x109              265                  * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff72093b088`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff7208214f3` and is now `0x7ff7208214f8`. The instruction is 5 bytes long (`e8 b3 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f8 <main.main_Next+18>:    call   0x7ff720823675 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214fd     <main.main_Next+23>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7208214f8` and is now `0x7ff7208214fd`. The instruction is 5 bytes long (`e8 78 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 674, line 124: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7208214fd <main.main_Next+23>:    lea    rcx,[rip+0x11ceb0]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821504     <main.main_Next+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff72093e3b4`. `rip` was `0x7ff7208214fd` and is now `0x7ff720821504`. The instruction is 7 bytes long (`48 8d 0d b0 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff720821504 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317ae0]        # 0x7ff720b38fec <Move_X>
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082150c     <main.main_Next+38>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff720821504` and is now `0x7ff72082150c`. The instruction is 8 bytes long (`f3 0f 10 05 e0 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 35 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff72082150c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317adc]        # 0x7ff720b38ff0 <Move_Y>
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821514     <main.main_Next+46>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff72082150c` and is now `0x7ff720821514`. The instruction is 8 bytes long (`f3 0f 10 0d dc 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 36 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff720821514 <main.main_Next+46>:    call   0x7ff720823b4a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821519     <main.main_Next+51>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660      * r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff72093b088` and is now `0xa9a6480`. `rip` was `0x7ff720821514` and is now `0x7ff720821519`. The instruction is 5 bytes long (`e8 31 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 674, line 128: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff720821519 <main.main_Next+51>:    lea    rcx,[rip+0x11ce94]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821520     <main.main_Next+58>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff720821519` and is now `0x7ff720821520`. The instruction is 7 bytes long (`48 8d 0d 94 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff720821520 <main.main_Next+58>:    call   0x7ff720823bb7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821525     <main.main_Next+63>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821520` and is now `0x7ff720821525`. The instruction is 5 bytes long (`e8 92 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 674, line 130: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff720821525 <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152a     <main.main_Next+68>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x2093e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff72093e3b4` and is now `0x45`. `rip` was `0x7ff720821525` and is now `0x7ff72082152a`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 674, line 131: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff72082152a <main.main_Next+68>:    call   0x7ff720821684 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152f     <main.main_Next+73>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9a6480` and is now `0x7ff72093b088`. `rip` was `0x7ff72082152a` and is now `0x7ff72082152f`. The instruction is 5 bytes long (`e8 55 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff72082152f <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821531     <main.main_Next+75>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff72082152f` and is now `0x7ff720821531`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff720821531 <main.main_Next+75>:    je     0x7ff720821538 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821538     <main.main_Doors>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff720821531` and is now `0x7ff720821538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff720821538 <main.main_Doors>:    call   0x7ff720821c37 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082153d     <main.main_Doors+5>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821538` and is now `0x7ff72082153d`. The instruction is 5 bytes long (`e8 fa 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff72082153d <main.main_Doors+5>:    call   0x7ff72082568f <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821542     <main.main_Doors+10>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff72082153d` and is now `0x7ff720821542`. The instruction is 5 bytes long (`e8 4d 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff720821542 <main.main_Doors+10>:    call   0x7ff720824347 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821547     <main.main_Doors+15>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff720b39790     140699382290320      * r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3daaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3daaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3daaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3daaaaab, 0x0}, uint128 = 0x3daaaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff720b39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff72093b088` and is now `0x7ff72093e64c`. `rip` was `0x7ff720821542` and is now `0x7ff720821547`. The instruction is 5 bytes long (`e8 00 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff720821547 <main.main_Doors+15>:    call   0x7ff72082376f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082154c     <main.main_Doors+20>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff720b39790     140699382290320        r10 0x7ff72093e64c     140699380213324        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rip` was `0x7ff720821547` and is now `0x7ff72082154c`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff72082154c <main.main_Doors+20>:    call   0x7ff720824992 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x950d180          156291456            * rip    0x7ff720821551     <main.main_Doors+25>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x950d240          156291648              r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff720b39790` and is now `0x950d240`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x950d180`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff72082154c` and is now `0x7ff720821551`. The instruction is 5 bytes long (`e8 41 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821551 <main.main_Doors+25>:    call   0x7ff720822d54 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x959f010          156889104            * rip    0x7ff720821556     <main.main_Doors+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0xa9fdcc0          178248896              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x950d240` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xa9fdcc0`. `r8` was `0x950d180` and is now `0x959f010`. `rip` was `0x7ff720821551` and is now `0x7ff720821556`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff720821556 <main.main_Doors+30>:    call   0x7ff720825057 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff72082155b     <main.main_Doors+35>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff720bab048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xa9fdcc0` and is now `0x0`. `r8` was `0x959f010` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x7ff72093e64c` and is now `0x961ffe0`. `rip` was `0x7ff720821556` and is now `0x7ff72082155b`. The instruction is 5 bytes long (`e8 fc 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff72082155b <main.main_Doors+35>:    call   0x7ff72082269d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821560     <main.main_Doors+40>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba63f0     140699382735856        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff720bab048`. `r11` was `0x0` and is now `0x7ff720ba63f0`. `rip` was `0x7ff72082155b` and is now `0x7ff720821560`. The instruction is 5 bytes long (`e8 3d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 674, line 144: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff720821560 <main.main_Doors+40>:    call   0x7ff720824257 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821565     <main.main_Doors+45>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
  rdx 0x7ff720bab048     140699382755400      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff720ba63f0` and is now `0x3f800000`. `rip` was `0x7ff720821560` and is now `0x7ff720821565`. The instruction is 5 bytes long (`e8 f2 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 674, line 145: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821565 <main.main_Doors+45>:    call   0x7ff720822d69 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x959f010          156889104            * rip    0x7ff72082156a     <main.main_Doors+50>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95592e0          156603104            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x0}, v2_double = {0xea0, 0x0}, v16_int8 = {0xa0, 0xe, 0x0 <repeats 14 times>}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x0}, v2_int64 = {0xea0, 0x0}, uint128 = 0xea0}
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
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff720bab048` and is now `0x95592e0`. `r8` was `0x95999b0` and is now `0x959f010`. `r9` was `0x95999b0` and is now `0x1405`. `r10` was `0x961ffe0` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff720821565` and is now `0x7ff72082156a`. The instruction is 5 bytes long (`e8 ff 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 674, line 146: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff72082156a <main.main_Doors+50>:    call   0x7ff7208249de <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9551fc0          156573632            * rip    0x7ff72082156f     <main.main_Doors+55>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9554960          156584288              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9554960`. `rdx` was `0x95592e0` and is now `0x5ffe28`. `r8` was `0x959f010` and is now `0x9551fc0`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff72082156a` and is now `0x7ff72082156f`. The instruction is 5 bytes long (`e8 6f 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 674, line 147: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x7ff72082156f <main.main_Doors+55>:    call   0x7ff720825713 <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff720821574     <main.main_Doors+60>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba66f8     140699382736632        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff720bab048`. `rcx` was `0x9554960` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x7ff720bab048`. `r8` was `0x9551fc0` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x4` and is now `0x961ffe0`. `r11` was `0x0` and is now `0x7ff720ba66f8`. `rip` was `0x7ff72082156f` and is now `0x7ff720821574`. The instruction is 5 bytes long (`e8 9f 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 674, line 148: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff720821574 <main.main_Doors+60>:    call   0x7ff720823884 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff720821579     <main.main_Doors+65>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x721560           7476576              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x1`. `rcx` was `0xff` and is now `0x721560`. `rdx` was `0x7ff720bab048` and is now `0x0`. `r8` was `0x95999b0` and is now `0x0`. `r9` was `0x95999b0` and is now `0x0`. `r10` was `0x961ffe0` and is now `0xc1f0`. `r11` was `0x7ff720ba66f8` and is now `0x39e800`. `rip` was `0x7ff720821574` and is now `0x7ff720821579`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 674, line 149: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff720821579 <main.main_Doors+65>:    jmp    0x7ff7208214e6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7208214e6     <main.main_Next>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x721560           7476576                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff720821579` and is now `0x7ff7208214e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7208214e6 <main.main_Next>:    call   0x7ff720823845 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214eb     <main.main_Next+5>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x721560` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x39e800` and is now `0x246`. `rip` was `0x7ff7208214e6` and is now `0x7ff7208214eb`. The instruction is 5 bytes long (`e8 5a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7208214eb <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214ed     <main.main_Next+7>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7208214eb` and is now `0x7ff7208214ed`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7208214ed <main.main_Next+7>:    je     0x7ff72082157e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f3     <main.main_Next+13>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7208214ed` and is now `0x7ff7208214f3`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f3 <main.main_Next+13>:    call   0x7ff7208235ab <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f8     <main.main_Next+18>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x109              265                  * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff72093b088`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff7208214f3` and is now `0x7ff7208214f8`. The instruction is 5 bytes long (`e8 b3 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f8 <main.main_Next+18>:    call   0x7ff720823675 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214fd     <main.main_Next+23>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7208214f8` and is now `0x7ff7208214fd`. The instruction is 5 bytes long (`e8 78 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 674, line 124: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7208214fd <main.main_Next+23>:    lea    rcx,[rip+0x11ceb0]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821504     <main.main_Next+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff72093e3b4`. `rip` was `0x7ff7208214fd` and is now `0x7ff720821504`. The instruction is 7 bytes long (`48 8d 0d b0 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff720821504 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317ae0]        # 0x7ff720b38fec <Move_X>
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082150c     <main.main_Next+38>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff720821504` and is now `0x7ff72082150c`. The instruction is 8 bytes long (`f3 0f 10 05 e0 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 64 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff72082150c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317adc]        # 0x7ff720b38ff0 <Move_Y>
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821514     <main.main_Next+46>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff72082150c` and is now `0x7ff720821514`. The instruction is 8 bytes long (`f3 0f 10 0d dc 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 65 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff720821514 <main.main_Next+46>:    call   0x7ff720823b4a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821519     <main.main_Next+51>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660      * r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff72093b088` and is now `0xa9a6480`. `rip` was `0x7ff720821514` and is now `0x7ff720821519`. The instruction is 5 bytes long (`e8 31 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 674, line 128: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff720821519 <main.main_Next+51>:    lea    rcx,[rip+0x11ce94]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821520     <main.main_Next+58>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff720821519` and is now `0x7ff720821520`. The instruction is 7 bytes long (`48 8d 0d 94 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff720821520 <main.main_Next+58>:    call   0x7ff720823bb7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821525     <main.main_Next+63>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821520` and is now `0x7ff720821525`. The instruction is 5 bytes long (`e8 92 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 674, line 130: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff720821525 <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152a     <main.main_Next+68>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x2093e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff72093e3b4` and is now `0x45`. `rip` was `0x7ff720821525` and is now `0x7ff72082152a`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 674, line 131: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff72082152a <main.main_Next+68>:    call   0x7ff720821684 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152f     <main.main_Next+73>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9a6480` and is now `0x7ff72093b088`. `rip` was `0x7ff72082152a` and is now `0x7ff72082152f`. The instruction is 5 bytes long (`e8 55 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff72082152f <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821531     <main.main_Next+75>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff72082152f` and is now `0x7ff720821531`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff720821531 <main.main_Next+75>:    je     0x7ff720821538 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821538     <main.main_Doors>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff720821531` and is now `0x7ff720821538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff720821538 <main.main_Doors>:    call   0x7ff720821c37 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082153d     <main.main_Doors+5>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821538` and is now `0x7ff72082153d`. The instruction is 5 bytes long (`e8 fa 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff72082153d <main.main_Doors+5>:    call   0x7ff72082568f <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821542     <main.main_Doors+10>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff72082153d` and is now `0x7ff720821542`. The instruction is 5 bytes long (`e8 4d 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff720821542 <main.main_Doors+10>:    call   0x7ff720824347 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821547     <main.main_Doors+15>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff720b39790     140699382290320      * r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3e2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3e2aaaab, 0x0}, uint128 = 0x3e2aaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff720b39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff72093b088` and is now `0x7ff72093e64c`. `rip` was `0x7ff720821542` and is now `0x7ff720821547`. The instruction is 5 bytes long (`e8 00 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff720821547 <main.main_Doors+15>:    call   0x7ff72082376f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082154c     <main.main_Doors+20>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff720b39790     140699382290320        r10 0x7ff72093e64c     140699380213324        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rip` was `0x7ff720821547` and is now `0x7ff72082154c`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff72082154c <main.main_Doors+20>:    call   0x7ff720824992 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9504c00          156257280            * rip    0x7ff720821551     <main.main_Doors+25>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9504cc0          156257472              r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff720b39790` and is now `0x9504cc0`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9504c00`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff72082154c` and is now `0x7ff720821551`. The instruction is 5 bytes long (`e8 41 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821551 <main.main_Doors+25>:    call   0x7ff720822d54 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x959f010          156889104            * rip    0x7ff720821556     <main.main_Doors+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0xa9fdcc0          178248896              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x9504cc0` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xa9fdcc0`. `r8` was `0x9504c00` and is now `0x959f010`. `rip` was `0x7ff720821551` and is now `0x7ff720821556`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff720821556 <main.main_Doors+30>:    call   0x7ff720825057 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff72082155b     <main.main_Doors+35>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff720bab048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xa9fdcc0` and is now `0x0`. `r8` was `0x959f010` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x7ff72093e64c` and is now `0x961ffe0`. `rip` was `0x7ff720821556` and is now `0x7ff72082155b`. The instruction is 5 bytes long (`e8 fc 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff72082155b <main.main_Doors+35>:    call   0x7ff72082269d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821560     <main.main_Doors+40>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba63f0     140699382735856        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff720bab048`. `r11` was `0x0` and is now `0x7ff720ba63f0`. `rip` was `0x7ff72082155b` and is now `0x7ff720821560`. The instruction is 5 bytes long (`e8 3d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 674, line 144: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff720821560 <main.main_Doors+40>:    call   0x7ff720824257 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821565     <main.main_Doors+45>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
  rdx 0x7ff720bab048     140699382755400      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff720ba63f0` and is now `0x3f800000`. `rip` was `0x7ff720821560` and is now `0x7ff720821565`. The instruction is 5 bytes long (`e8 f2 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 674, line 145: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821565 <main.main_Doors+45>:    call   0x7ff720822d69 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x959f010          156889104            * rip    0x7ff72082156a     <main.main_Doors+50>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95592e0          156603104            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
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
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff720bab048` and is now `0x95592e0`. `r8` was `0x95999b0` and is now `0x959f010`. `r9` was `0x95999b0` and is now `0x1405`. `r10` was `0x961ffe0` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff720821565` and is now `0x7ff72082156a`. The instruction is 5 bytes long (`e8 ff 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 674, line 146: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff72082156a <main.main_Doors+50>:    call   0x7ff7208249de <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x950d180          156291456            * rip    0x7ff72082156f     <main.main_Doors+55>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x950fb20          156302112              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x950fb20`. `rdx` was `0x95592e0` and is now `0x5ffe28`. `r8` was `0x959f010` and is now `0x950d180`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff72082156a` and is now `0x7ff72082156f`. The instruction is 5 bytes long (`e8 6f 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 674, line 147: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x7ff72082156f <main.main_Doors+55>:    call   0x7ff720825713 <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff720821574     <main.main_Doors+60>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba66f8     140699382736632        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff720bab048`. `rcx` was `0x950fb20` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x7ff720bab048`. `r8` was `0x950d180` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x4` and is now `0x961ffe0`. `r11` was `0x0` and is now `0x7ff720ba66f8`. `rip` was `0x7ff72082156f` and is now `0x7ff720821574`. The instruction is 5 bytes long (`e8 9f 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 84 of 674, line 148: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff720821574 <main.main_Doors+60>:    call   0x7ff720823884 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff720821579     <main.main_Doors+65>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x721560           7476576              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x642b, 0x5353, 0xbc37, 0x3ff5, 0x642b, 0x5353, 0xbc37, 0x3ff5}, v8_half = {0x642b, 0x5353, 0xbc37, 0x3ff5, 0x642b, 0x5353, 0xbc37, 0x3ff5}, v4_float = {0x5353642b, 0x3ff5bc37, 0x5353642b, 0x3ff5bc37}, v2_double = {0x3ff5bc375353642b, 0x3ff5bc375353642b}, v16_int8 = {0x2b, 0x64, 0x53, 0x53, 0x37, 0xbc, 0xf5, 0x3f, 0x2b, 0x64, 0x53, 0x53, 0x37, 0xbc, 0xf5, 0x3f}, v8_int16 = {0x642b, 0x5353, 0xbc37, 0x3ff5, 0x642b, 0x5353, 0xbc37, 0x3ff5}, v4_int32 = {0x5353642b, 0x3ff5bc37, 0x5353642b, 0x3ff5bc37}, v2_int64 = {0x3ff5bc375353642b, 0x3ff5bc375353642b}, uint128 = 0x3ff5bc375353642b3ff5bc375353642b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xa160, 0x60e7, 0x2d47, 0x3fbe, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa160, 0x60e7, 0x2d47, 0x3fbe, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60e7a160, 0x3fbe2d47, 0x0, 0x0}, v2_double = {0x3fbe2d4760e7a160, 0x0}, v16_int8 = {0x60, 0xa1, 0xe7, 0x60, 0x47, 0x2d, 0xbe, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa160, 0x60e7, 0x2d47, 0x3fbe, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60e7a160, 0x3fbe2d47, 0x0, 0x0}, v2_int64 = {0x3fbe2d4760e7a160, 0x0}, uint128 = 0x3fbe2d4760e7a160}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x1`. `rcx` was `0xff` and is now `0x721560`. `rdx` was `0x7ff720bab048` and is now `0x0`. `r8` was `0x95999b0` and is now `0x0`. `r9` was `0x95999b0` and is now `0x0`. `r10` was `0x961ffe0` and is now `0x1`. `r11` was `0x7ff720ba66f8` and is now `0x39e800`. `rip` was `0x7ff720821574` and is now `0x7ff720821579`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 674, line 149: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff720821579 <main.main_Doors+65>:    jmp    0x7ff7208214e6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7208214e6     <main.main_Next>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x721560           7476576                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff720821579` and is now `0x7ff7208214e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7208214e6 <main.main_Next>:    call   0x7ff720823845 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214eb     <main.main_Next+5>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x721560` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x39e800` and is now `0x246`. `rip` was `0x7ff7208214e6` and is now `0x7ff7208214eb`. The instruction is 5 bytes long (`e8 5a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7208214eb <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214ed     <main.main_Next+7>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7208214eb` and is now `0x7ff7208214ed`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7208214ed <main.main_Next+7>:    je     0x7ff72082157e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f3     <main.main_Next+13>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7208214ed` and is now `0x7ff7208214f3`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f3 <main.main_Next+13>:    call   0x7ff7208235ab <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f8     <main.main_Next+18>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x109              265                  * r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff72093b088`. `r11` was `0x246` and is now `0x3`. `rip` was `0x7ff7208214f3` and is now `0x7ff7208214f8`. The instruction is 5 bytes long (`e8 b3 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f8 <main.main_Next+18>:    call   0x7ff720823675 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214fd     <main.main_Next+23>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7208214f8` and is now `0x7ff7208214fd`. The instruction is 5 bytes long (`e8 78 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 674, line 124: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7208214fd <main.main_Next+23>:    lea    rcx,[rip+0x11ceb0]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821504     <main.main_Next+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff72093e3b4`. `rip` was `0x7ff7208214fd` and is now `0x7ff720821504`. The instruction is 7 bytes long (`48 8d 0d b0 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff720821504 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317ae0]        # 0x7ff720b38fec <Move_X>
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082150c     <main.main_Next+38>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff720821504` and is now `0x7ff72082150c`. The instruction is 8 bytes long (`f3 0f 10 05 e0 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 93 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff72082150c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317adc]        # 0x7ff720b38ff0 <Move_Y>
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821514     <main.main_Next+46>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff72082150c` and is now `0x7ff720821514`. The instruction is 8 bytes long (`f3 0f 10 0d dc 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 94 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff720821514 <main.main_Next+46>:    call   0x7ff720823b4a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821519     <main.main_Next+51>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660      * r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff72093b088` and is now `0xa9a6480`. `rip` was `0x7ff720821514` and is now `0x7ff720821519`. The instruction is 5 bytes long (`e8 31 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 674, line 128: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff720821519 <main.main_Next+51>:    lea    rcx,[rip+0x11ce94]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821520     <main.main_Next+58>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff720821519` and is now `0x7ff720821520`. The instruction is 7 bytes long (`48 8d 0d 94 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff720821520 <main.main_Next+58>:    call   0x7ff720823bb7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821525     <main.main_Next+63>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821520` and is now `0x7ff720821525`. The instruction is 5 bytes long (`e8 92 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 674, line 130: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff720821525 <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152a     <main.main_Next+68>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x2093e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff72093e3b4` and is now `0x45`. `rip` was `0x7ff720821525` and is now `0x7ff72082152a`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 674, line 131: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff72082152a <main.main_Next+68>:    call   0x7ff720821684 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152f     <main.main_Next+73>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9a6480` and is now `0x7ff72093b088`. `rip` was `0x7ff72082152a` and is now `0x7ff72082152f`. The instruction is 5 bytes long (`e8 55 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff72082152f <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821531     <main.main_Next+75>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff72082152f` and is now `0x7ff720821531`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff720821531 <main.main_Next+75>:    je     0x7ff720821538 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821538     <main.main_Doors>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff720821531` and is now `0x7ff720821538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff720821538 <main.main_Doors>:    call   0x7ff720821c37 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082153d     <main.main_Doors+5>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821538` and is now `0x7ff72082153d`. The instruction is 5 bytes long (`e8 fa 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff72082153d <main.main_Doors+5>:    call   0x7ff72082568f <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821542     <main.main_Doors+10>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff72082153d` and is now `0x7ff720821542`. The instruction is 5 bytes long (`e8 4d 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff720821542 <main.main_Doors+10>:    call   0x7ff720824347 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821547     <main.main_Doors+15>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff720b39790     140699382290320      * r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e800001, 0x0, 0x0, 0x0}, v2_double = {0x3e800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3e800001, 0x0}, uint128 = 0x3e800001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff720b39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff72093b088` and is now `0x7ff72093e64c`. `rip` was `0x7ff720821542` and is now `0x7ff720821547`. The instruction is 5 bytes long (`e8 00 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff720821547 <main.main_Doors+15>:    call   0x7ff72082376f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082154c     <main.main_Doors+20>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff720b39790     140699382290320        r10 0x7ff72093e64c     140699380213324        cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rip` was `0x7ff720821547` and is now `0x7ff72082154c`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff72082154c <main.main_Doors+20>:    call   0x7ff720824992 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x950d180          156291456            * rip    0x7ff720821551     <main.main_Doors+25>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x950d240          156291648              r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x0, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x0, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff720b39790` and is now `0x950d240`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x950d180`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x3` and is now `0x0`. `rip` was `0x7ff72082154c` and is now `0x7ff720821551`. The instruction is 5 bytes long (`e8 41 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821551 <main.main_Doors+25>:    call   0x7ff720822d54 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x959f010          156889104            * rip    0x7ff720821556     <main.main_Doors+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0xa9fdcc0          178248896              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x950d240` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xa9fdcc0`. `r8` was `0x950d180` and is now `0x959f010`. `rip` was `0x7ff720821551` and is now `0x7ff720821556`. The instruction is 5 bytes long (`e8 fe 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff720821556 <main.main_Doors+30>:    call   0x7ff720825057 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff72082155b     <main.main_Doors+35>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff720bab048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xa9fdcc0` and is now `0x0`. `r8` was `0x959f010` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x7ff72093e64c` and is now `0x961ffe0`. `rip` was `0x7ff720821556` and is now `0x7ff72082155b`. The instruction is 5 bytes long (`e8 fc 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff72082155b <main.main_Doors+35>:    call   0x7ff72082269d <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821560     <main.main_Doors+40>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba63f0     140699382735856        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff720bab048`. `r11` was `0x0` and is now `0x7ff720ba63f0`. `rip` was `0x7ff72082155b` and is now `0x7ff720821560`. The instruction is 5 bytes long (`e8 3d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 109 of 674, line 144: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x7ff720821560 <main.main_Doors+40>:    call   0x7ff720824257 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x7ff720bab048     140699382755400        r8  0x95999b0          156866992            * rip    0x7ff720821565     <main.main_Doors+45>
  rbx 0x7ff720bb3490     140699382789264        r9  0x95999b0          156866992              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x961ffe0          157417440              cs     0x33               51
  rdx 0x7ff720bab048     140699382755400      * r11 0x3f800000         1065353216             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x7ff720ba63f0` and is now `0x3f800000`. `rip` was `0x7ff720821560` and is now `0x7ff720821565`. The instruction is 5 bytes long (`e8 f2 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 110 of 674, line 145: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff720821565 <main.main_Doors+45>:    call   0x7ff720822d69 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x959f010          156889104            * rip    0x7ff72082156a     <main.main_Doors+50>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95592e0          156603104            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xea0, 0x0, 0x0, 0x7ffd}, v2_double = {0xea0, 0x7ffd00000000}, v16_int8 = {0xa0, 0xe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xea0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xea0, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xea0, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000ea0}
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
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff720bab048` and is now `0x95592e0`. `r8` was `0x95999b0` and is now `0x959f010`. `r9` was `0x95999b0` and is now `0x1405`. `r10` was `0x961ffe0` and is now `0x4`. `r11` was `0x3f800000` and is now `0x5ff9a0`. `rip` was `0x7ff720821565` and is now `0x7ff72082156a`. The instruction is 5 bytes long (`e8 ff 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 674, line 146: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff72082156a <main.main_Doors+50>:    call   0x7ff7208249de <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9511240          156308032            * rip    0x7ff72082156f     <main.main_Doors+55>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9513be0          156318688              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9513be0`. `rdx` was `0x95592e0` and is now `0x5ffe28`. `r8` was `0x959f010` and is now `0x9511240`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff72082156a` and is now `0x7ff72082156f`. The instruction is 5 bytes long (`e8 6f 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 112 of 674, line 147: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x7ff72082156f <main.main_Doors+55>:    call   0x7ff720825713 <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x7ff720bab048     140699382755400      * r8  0x95999b0          156866992            * rip    0x7ff720821574     <main.main_Doors+60>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x95999b0          156866992            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x961ffe0          157417440              cs     0x33               51
* rdx 0x7ff720bab048     140699382755400      * r11 0x7ff720ba66f8     140699382736632        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff720bab048`. `rcx` was `0x9513be0` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x7ff720bab048`. `r8` was `0x9511240` and is now `0x95999b0`. `r9` was `0x0` and is now `0x95999b0`. `r10` was `0x4` and is now `0x961ffe0`. `r11` was `0x0` and is now `0x7ff720ba66f8`. `rip` was `0x7ff72082156f` and is now `0x7ff720821574`. The instruction is 5 bytes long (`e8 9f 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 113 of 674, line 148: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff720821574 <main.main_Doors+60>:    call   0x7ff720823884 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff720821579     <main.main_Doors+65>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x721560           7476576              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x7fc9, 0x9337, 0x8925, 0x3ff7, 0x7fc9, 0x9337, 0x8925, 0x3ff7}, v8_half = {0x7fc9, 0x9337, 0x8925, 0x3ff7, 0x7fc9, 0x9337, 0x8925, 0x3ff7}, v4_float = {0x93377fc9, 0x3ff78925, 0x93377fc9, 0x3ff78925}, v2_double = {0x3ff7892593377fc9, 0x3ff7892593377fc9}, v16_int8 = {0xc9, 0x7f, 0x37, 0x93, 0x25, 0x89, 0xf7, 0x3f, 0xc9, 0x7f, 0x37, 0x93, 0x25, 0x89, 0xf7, 0x3f}, v8_int16 = {0x7fc9, 0x9337, 0x8925, 0x3ff7, 0x7fc9, 0x9337, 0x8925, 0x3ff7}, v4_int32 = {0x93377fc9, 0x3ff78925, 0x93377fc9, 0x3ff78925}, v2_int64 = {0x3ff7892593377fc9, 0x3ff7892593377fc9}, uint128 = 0x3ff7892593377fc93ff7892593377fc9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb9e0, 0xfe41, 0xcee3, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb9e0, 0xfe41, 0xcee3, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfe41b9e0, 0x3fbccee3, 0x0, 0x0}, v2_double = {0x3fbccee3fe41b9e0, 0x0}, v16_int8 = {0xe0, 0xb9, 0x41, 0xfe, 0xe3, 0xce, 0xbc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb9e0, 0xfe41, 0xcee3, 0x3fbc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfe41b9e0, 0x3fbccee3, 0x0, 0x0}, v2_int64 = {0x3fbccee3fe41b9e0, 0x0}, uint128 = 0x3fbccee3fe41b9e0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff720bab048` and is now `0x1`. `rcx` was `0xff` and is now `0x721560`. `rdx` was `0x7ff720bab048` and is now `0x0`. `r8` was `0x95999b0` and is now `0x0`. `r9` was `0x95999b0` and is now `0x0`. `r10` was `0x961ffe0` and is now `0x1`. `r11` was `0x7ff720ba66f8` and is now `0x39e800`. `rip` was `0x7ff720821574` and is now `0x7ff720821579`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 114 of 674, line 149: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff720821579 <main.main_Doors+65>:    jmp    0x7ff7208214e6 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7208214e6     <main.main_Next>
  rbx 0x7ff720bb3490     140699382789264        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x721560           7476576                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x39e800           3794944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff720821579` and is now `0x7ff7208214e6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7208214e6 <main.main_Next>:    call   0x7ff720823845 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214eb     <main.main_Next+5>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x721560` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x39e800` and is now `0x246`. `rip` was `0x7ff7208214e6` and is now `0x7ff7208214eb`. The instruction is 5 bytes long (`e8 5a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 116 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7208214eb <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214ed     <main.main_Next+7>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7208214eb` and is now `0x7ff7208214ed`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7208214ed <main.main_Next+7>:    je     0x7ff72082157e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f3     <main.main_Next+13>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7208214ed` and is now `0x7ff7208214f3`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f3 <main.main_Next+13>:    call   0x7ff7208235ab <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214f8     <main.main_Next+18>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x109              265                  * r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff72093b088`. `r11` was `0x246` and is now `0x4`. `rip` was `0x7ff7208214f3` and is now `0x7ff7208214f8`. The instruction is 5 bytes long (`e8 b3 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff7208214f8 <main.main_Next+18>:    call   0x7ff720823675 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7208214fd     <main.main_Next+23>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
* rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff7208214f8` and is now `0x7ff7208214fd`. The instruction is 5 bytes long (`e8 78 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 674, line 124: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff7208214fd <main.main_Next+23>:    lea    rcx,[rip+0x11ceb0]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821504     <main.main_Next+30>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff72093e3b4`. `rip` was `0x7ff7208214fd` and is now `0x7ff720821504`. The instruction is 7 bytes long (`48 8d 0d b0 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff720821504 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317ae0]        # 0x7ff720b38fec <Move_X>
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082150c     <main.main_Next+38>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38fec
0x7ff720b38fec <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38fec`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff720821504` and is now `0x7ff72082150c`. The instruction is 8 bytes long (`f3 0f 10 05 e0 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38fec`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 122 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff72082150c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317adc]        # 0x7ff720b38ff0 <Move_Y>
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821514     <main.main_Next+46>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) x/4xb 0x7ff720b38ff0
0x7ff720b38ff0 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff720b38ff0`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff72082150c` and is now `0x7ff720821514`. The instruction is 8 bytes long (`f3 0f 10 0d dc 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff720b38ff0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 123 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff720821514 <main.main_Next+46>:    call   0x7ff720823b4a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821519     <main.main_Next+51>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660      * r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff72093b088` and is now `0xa9a6480`. `rip` was `0x7ff720821514` and is now `0x7ff720821519`. The instruction is 5 bytes long (`e8 31 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 124 of 674, line 128: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff720821519 <main.main_Next+51>:    lea    rcx,[rip+0x11ce94]        # 0x7ff72093e3b4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821520     <main.main_Next+58>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72093e3b4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff720821519` and is now `0x7ff720821520`. The instruction is 7 bytes long (`48 8d 0d 94 ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff720821520 <main.main_Next+58>:    call   0x7ff720823bb7 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821525     <main.main_Next+63>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff72093e3b4     140699380212660        r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821520` and is now `0x7ff720821525`. The instruction is 5 bytes long (`e8 92 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 674, line 130: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff720821525 <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152a     <main.main_Next+68>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xa9a6480          177890432              cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x2093e3b4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff72093e3b4` and is now `0x45`. `rip` was `0x7ff720821525` and is now `0x7ff72082152a`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 674, line 131: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff72082152a <main.main_Next+68>:    call   0x7ff720821684 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082152f     <main.main_Next+73>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xa9a6480` and is now `0x7ff72093b088`. `rip` was `0x7ff72082152a` and is now `0x7ff72082152f`. The instruction is 5 bytes long (`e8 55 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 128 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff72082152f <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821531     <main.main_Next+75>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff72082152f` and is now `0x7ff720821531`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff720821531 <main.main_Next+75>:    je     0x7ff720821538 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821538     <main.main_Doors>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff720821531` and is now `0x7ff720821538`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff720821538 <main.main_Doors>:    call   0x7ff720821c37 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082153d     <main.main_Doors+5>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff720821538` and is now `0x7ff72082153d`. The instruction is 5 bytes long (`e8 fa 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff72082153d <main.main_Doors+5>:    call   0x7ff72082568f <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821542     <main.main_Doors+10>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff72093b088     140699380199560        cs     0x33               51
  rdx 0x44               68                     r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff72082153d` and is now `0x7ff720821542`. The instruction is 5 bytes long (`e8 4d 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 132 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff720821542 <main.main_Doors+10>:    call   0x7ff720824347 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff720821547     <main.main_Doors+15>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff720b39790     140699382290320      * r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3eaaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3eaa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3eaaaaab, 0x0}, uint128 = 0x3eaaaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff720b39790`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff72093b088` and is now `0x7ff72093e64c`. `rip` was `0x7ff720821542` and is now `0x7ff720821547`. The instruction is 5 bytes long (`e8 00 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 133 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff720821547 <main.main_Doors+15>:    call   0x7ff72082376f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72082154c     <main.main_Doors+20>
  rbx 0x7ff720bb3490     140699382789264        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff720b39790     140699382290320        r10 0x7ff72093e64c     140699380213324        cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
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
- **Registers:**  `rip` was `0x7ff720821547` and is now `0x7ff72082154c`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 134 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff72082154c <main.main_Doors+20>:    call   0x7ff720824992 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9511240          156308032            * rip    0x7ff720821551     <main.main_Doors+25>
  rbx 0x7ff720bb3490     140699382789264      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9511300          156308224              r10 0x7ff72093e64c     140699380213324        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8db0           7245232                es     0x2b               43
  rbp 0x7ff720bb3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8940           7244096                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff720bb3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff720bb3490
0x5ffe80:    0x0000000000000001    0x00007ff7208210c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_double = {0x0, 0xc18888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc188}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc18888a9}, v2_int64 = {0x0, 0xc18888a93fccccfd}, uint128 = 0xc18888a93fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff720b39790` and is now `0x9511300`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9511240`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x4` and is now `0x0`. `rip` was `0x7ff72082154c` and is now `0x7ff720821551`. The instruction is 5 bytes long (`e8 41 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 134 of the 674 steps of `shoot`.** You find all of them in the extra book [64-weapon.pdf](../textbook/steps/64-weapon.pdf).

---

## More Programs

The extra book [64-weapon.pdf](../textbook/steps/64-weapon.pdf) shows the steps of the other programs of this chapter, too: `blast` (620), `broken` (326), `cross` (446), `fixed` (326), `kick` (789), `shotgun` (677).

[Back to Week 92](WEEK092.md)
