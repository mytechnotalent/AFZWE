# Week 93a: Every Line and Every Step in GDB

This is the second notebook of [Week 93](WEEK093.md), *An Enemy That Thinks: Seven States, Eyes and Ears*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `fight.asm`: the source code

```nasm
;
; FILE: fight.asm
;
; DESCRIPTION:
; The enemies wake up, and they fight.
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
extern DrawText                                                 ; draws text
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern Health                                                   ; health of the player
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
extern Reset_Health                                             ; makes the player healthy
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Enemies                                             ; runs all enemies for one picture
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
  db        "Enemies", 0                                        ; title of the window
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
Form:
  db        "health %d", 0                                      ; line for the number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Written:
  resb      48                                                  ; room for the finished line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map and fights.
;
; @details The enemies look, walk, aim, shoot and fall.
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
  call      Reset_Health                                        ; full health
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
  call      Step_Enemies                                        ; the enemies live
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Draw_Weapon                                         ; the weapon in the hand
  mov       r8d, [Health]                                       ; load the health
  lea       rcx, [Written]                                      ; load address of the room
  lea       rdx, [Form]                                         ; load address of the form
  call      sprintf                                             ; write the line into memory
  lea       rcx, [Written]                                      ; load address of the text
  mov       edx, 20                                             ; load X
  mov       r8d, 16                                             ; load Y
  mov       r9d, 20                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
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
| 22       | `extern DrawText`               | `DrawText` is not in this file. The linker finds it in a library. |
| 23       | `extern Drop_Body`              | `Drop_Body` is not in this file. The linker finds it in another file. |
| 24       | `extern Fall_Body`              | `Fall_Body` is not in this file. The linker finds it in another file. |
| 25       | `extern Health`                 | `Health` is not in this file. The linker finds it in a library. |
| 26       | `extern IsKeyPressed`           | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 27       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 28       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 29       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 30       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 31       | `extern Load_Things`            | `Load_Things` is not in this file. The linker finds it in another file. |
| 32       | `extern Load_Weapons`           | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 33       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 34       | `extern Move_Body`              | `Move_Body` is not in this file. The linker finds it in another file. |
| 35       | `extern Move_Doors`             | `Move_Doors` is not in this file. The linker finds it in another file. |
| 36       | `extern Move_X`                 | `Move_X` is not in this file. The linker finds it in a library. |
| 37       | `extern Move_Y`                 | `Move_Y` is not in this file. The linker finds it in a library. |
| 38       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 39       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 40       | `extern Place_Player`           | `Place_Player` is not in this file. The linker finds it in another file. |
| 41       | `extern Player`                 | `Player` is not in this file. The linker finds it in a library. |
| 42       | `extern Reset_Health`           | `Reset_Health` is not in this file. The linker finds it in another file. |
| 43       | `extern Reset_Weapon`           | `Reset_Weapon` is not in this file. The linker finds it in another file. |
| 44       | `extern Set_Eye`                | `Set_Eye` is not in this file. The linker finds it in another file. |
| 45       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 46       | `extern sprintf`                | `sprintf` is not in this file. The linker finds it in a library. |
| 47       | `extern Start_Light`            | `Start_Light` is not in this file. The linker finds it in another file. |
| 48       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 49       | `extern Step_Enemies`           | `Step_Enemies` is not in this file. The linker finds it in another file. |
| 50       | `extern Step_Things`            | `Step_Things` is not in this file. The linker finds it in another file. |
| 51       | `extern Step_Weapon`            | `Step_Weapon` is not in this file. The linker finds it in another file. |
| 52       | `extern Stop_Light`             | `Stop_Light` is not in this file. The linker finds it in another file. |
| 53       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 54       | `extern Turn_Player`            | `Turn_Player` is not in this file. The linker finds it in another file. |
| 55       | `extern Use_Hand`               | `Use_Hand` is not in this file. The linker finds it in another file. |
| 56       | `extern Walk_Player`            | `Walk_Player` is not in this file. The linker finds it in another file. |
| 58       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 64       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 65       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 66       | `db "Enemies", 0`               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 67       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 68       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 69       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 70       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 71       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 72       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 73       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 74       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 75       | `My_Place:`                     | A name for the memory that follows. In the code, `My_Place` is the address of its first byte, and `[My_Place]` is what lies there. |
| 76       | `dd 700.0, 440.0`               | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 77       | `My_Angle:`                     | A name for the memory that follows. In the code, `My_Angle` is the address of its first byte, and `[My_Angle]` is what lies there. |
| 78       | `dd 0.0`                        | It writes a number into memory. `dd` means 4 bytes for each number. |
| 79       | `Form:`                         | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 80       | `db "health %d", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 86       | `section .bss`                  | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 87       | `Written:`                      | A name for the memory that follows. In the code, `Written` is the address of its first byte, and `[Written]` is what lies there. |
| 88       | `resb 48`                       | It reserves room in memory: `48` times 1 byte. It is 0 when the program starts. |
| 94       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 104      | `main:`                         | The function `main` begins here. What it does: Walks through the map and fights. |
| 105      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 106      | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 107      | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 109      | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 110      | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 111      | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 112      | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 113      | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 115      | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 116      | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 117      | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 118      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 119      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 120      | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 121      | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 122      | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 123      | `call Load_Things`              | It calls the function `Load_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Things`. When `Load_Things` is done, its `ret` comes back to the next line. What `Load_Things` does: Puts all things in their places. |
| 124      | `call Load_Weapons`             | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 125      | `call Reset_Weapon`             | It calls the function `Reset_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Reset_Weapon`. When `Reset_Weapon` is done, its `ret` comes back to the next line. What `Reset_Weapon` does: Gives the player a new start. |
| 126      | `call Place_Player`             | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 127      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 128      | `call Drop_Body`                | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 129      | `mov rax, [My_Place]`           | It goes to the memory at the place that is called `My_Place`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 130      | `mov [Player+Body.x], rax`      | It copies the number in `rax` into the memory at the address of `Player` plus the distance of the field `Body.x` (8 bytes). The old number there is gone. No flag changes. |
| 131      | `mov eax, [My_Angle]`           | It goes to the memory at the place that is called `My_Angle`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 132      | `mov [Player+Body.angle], eax`  | It copies the number in `eax` into the memory at the address of `Player` plus the distance of the field `Body.angle` (4 bytes). The old number there is gone. No flag changes. |
| 133      | `call Reset_Health`             | It calls the function `Reset_Health`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Reset_Health`. When `Reset_Health` is done, its `ret` comes back to the next line. What `Reset_Health` does: Makes the player healthy. |
| 134      | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 135      | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 136      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 137      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 138      | `call Turn_Player`              | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 139      | `call Walk_Player`              | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 140      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 141      | `movss xmm0, [Move_X]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 142      | `movss xmm1, [Move_Y]`          | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 143      | `call Move_Body`                | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 144      | `lea rcx, [Player]`             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 145      | `call Fall_Body`                | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 146      | `mov ecx, 'E'`                  | It puts the letter E (code 69) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 147      | `call IsKeyPressed`             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 148      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 149      | `jz .main_Doors`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Doors`. If no, it simply goes on with the next line. |
| 150      | `call Use_Hand`                 | It calls the function `Use_Hand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Use_Hand`. When `Use_Hand` is done, its `ret` comes back to the next line. What `Use_Hand` does: Uses what is in front of us. |
| 151      | `.main_Doors:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Doors`. |
| 152      | `call Move_Doors`               | It calls the function `Move_Doors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Doors`. When `Move_Doors` is done, its `ret` comes back to the next line. What `Move_Doors` does: Moves all doors and lifts. |
| 153      | `call Step_Weapon`              | It calls the function `Step_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Weapon`. When `Step_Weapon` is done, its `ret` comes back to the next line. What `Step_Weapon` does: Reads the keys of the weapon. |
| 154      | `call Step_Things`              | It calls the function `Step_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Things`. When `Step_Things` is done, its `ret` comes back to the next line. What `Step_Things` does: Runs all items and effects. |
| 155      | `call Set_Eye`                  | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 156      | `call Step_Enemies`             | It calls the function `Step_Enemies`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Enemies`. When `Step_Enemies` is done, its `ret` comes back to the next line. What `Step_Enemies` does: Runs all enemies for one picture. |
| 157      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 158      | `call Start_Light`              | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 159      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 160      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 161      | `call Draw_Things`              | It calls the function `Draw_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Things`. When `Draw_Things` is done, its `ret` comes back to the next line. What `Draw_Things` does: Draws all things. |
| 162      | `call Stop_Light`               | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 163      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 164      | `call Draw_Weapon`              | It calls the function `Draw_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Weapon`. When `Draw_Weapon` is done, its `ret` comes back to the next line. What `Draw_Weapon` does: Draws the weapon in the hand. |
| 165      | `mov r8d, [Health]`             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 166      | `lea rcx, [Written]`            | It works out the address of `Written` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 167      | `lea rdx, [Form]`               | It works out the address of `Form` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 168      | `call sprintf`                  | It calls the function `sprintf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `sprintf`. When `sprintf` is done, its `ret` comes back to the next line. What `sprintf` does: writes text into memory. |
| 169      | `lea rcx, [Written]`            | It works out the address of `Written` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 170      | `mov edx, 20`                   | It puts the number 20 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 171      | `mov r8d, 16`                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 172      | `mov r9d, 20`                   | It puts the number 20 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 173      | `mov dword [rsp+32], GREEN`     | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 174      | `call DrawText`                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 175      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 176      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 177      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 178      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 179      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 180      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 181      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 182      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `fight` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK093
PS> ..\engine\build.ps1 fight
Built: fight.exe
PS> gdb -q .\fight.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff61bd31450 in main ()
(gdb) x/i $rip
=> 0x7ff61bd31450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 93 fight
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 114, line 106: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff61bd31450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0c3610     140695009244688        r8  0x6efc90           7273616              * rip    0x7ff61bd31454     <main+4>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6e9f88           7249800                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa4341363f71f     180543570573087        cs     0x33               51
  rdx 0x6e8e30           7245360                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff61bd31450` and is now `0x7ff61bd31454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 114, line 107: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff61bd31454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff61be4b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff61c0c3610     140695009244688        r8  0x6efc90           7273616              * rip    0x7ff61bd3145b     <main+11>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6e9f88           7249800                eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4b000     140695006654464        r10 0xa4341363f71f     180543570573087        cs     0x33               51
  rdx 0x6e8e30           7245360                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff61be4b000`. `rip` was `0x7ff61bd31454` and is now `0x7ff61bd3145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 114, line 108: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff61bd3145b <main+11>:    call   0x7ff61bd33870 <Open_Screen>
(gdb) nexti
[New Thread 16332.0x422c]
[New Thread 16332.0x5228]
[New Thread 16332.0x4e30]
[New Thread 16332.0x4794]
[Thread 16332.0x4794 exited with code 0]
[New Thread 16332.0x3b50]
[New Thread 16332.0x688c]
[New Thread 16332.0x27a0]
[New Thread 16332.0x2c94]
[Thread 16332.0x2c94 exited with code 0]
[Thread 16332.0x3b50 exited with code 1]
[New Thread 16332.0x2278]
[New Thread 16332.0x1efc]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff61bd31460     <main+16>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x36, 0x35, 0x2d, 0x65, 0x6e, 0x65, 0x6d, 0x79}, v8_half = {0x36, 0x35, 0x2d, 0x65, 0x6e, 0x65, 0x6d, 0x79}, v4_float = {0x350036, 0x65002d, 0x65006e, 0x79006d}, v2_double = {0x65002d00350036, 0x79006d0065006e}, v16_int8 = {0x36, 0x0, 0x35, 0x0, 0x2d, 0x0, 0x65, 0x0, 0x6e, 0x0, 0x65, 0x0, 0x6d, 0x0, 0x79, 0x0}, v8_int16 = {0x36, 0x35, 0x2d, 0x65, 0x6e, 0x65, 0x6d, 0x79}, v4_int32 = {0x350036, 0x65002d, 0x65006e, 0x79006d}, v2_int64 = {0x65002d00350036, 0x79006d0065006e}, uint128 = 0x79006d0065006e0065002d00350036}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff61c0c3610` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff61be4b000` and is now `0x3c`. `rdx` was `0x6e8e30` and is now `0x71c18690`. `r8` was `0x6efc90` and is now `0xe3830d20`. `r9` was `0x6e9f88` and is now `0xbeeb8da01859f727`. `r10` was `0xa4341363f71f` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff61bd3145b` and is now `0x7ff61bd31460`. The instruction is 5 bytes long (`e8 10 24 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 114, line 109: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff61bd31460 <main+16>:    lea    rcx,[rip+0x119ba1]        # 0x7ff61be4b008 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff61bd31467     <main+23>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4b008     140695006654472        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b008` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff61be4b008`. `rip` was `0x7ff61bd31460` and is now `0x7ff61bd31467`. The instruction is 7 bytes long (`48 8d 0d a1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 114, line 110: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff61bd31467 <main+23>:    call   0x7ff61bd34b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3146c     <main+28>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd53461          215299169            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff61be4b008` and is now `0xcd53461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff61bd31467` and is now `0x7ff61bd3146c`. The instruction is 5 bytes long (`e8 c0 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 114, line 111: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff61bd3146c <main+28>:    lea    rcx,[rip+0x119bab]        # 0x7ff61be4b01e <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31473     <main+35>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4b01e     140695006654494        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b01e` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd53461` and is now `0x7ff61be4b01e`. `rip` was `0x7ff61bd3146c` and is now `0x7ff61bd31473`. The instruction is 7 bytes long (`48 8d 0d ab 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 114, line 112: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff61bd31473 <main+35>:    call   0x7ff61bd34b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31478     <main+40>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x111a3914         286931220              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff61be4b01e` and is now `0x111a3914`. `rip` was `0x7ff61bd31473` and is now `0x7ff61bd31478`. The instruction is 5 bytes long (`e8 b4 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 114, line 113: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff61bd31478 <main+40>:    lea    rcx,[rip+0x119bb0]        # 0x7ff61be4b02f <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3147f     <main+47>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4b02f     140695006654511        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b02f` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x111a3914` and is now `0x7ff61be4b02f`. `rip` was `0x7ff61bd31478` and is now `0x7ff61bd3147f`. The instruction is 7 bytes long (`48 8d 0d b0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 114, line 114: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff61bd3147f <main+47>:    call   0x7ff61bd34b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31484     <main+52>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x96bd2e8          158061288            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff61be4b02f` and is now `0x96bd2e8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff61bd3147f` and is now `0x7ff61bd31484`. The instruction is 5 bytes long (`e8 a8 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 114, line 115: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff61bd31484 <main+52>:    call   0x7ff61bd330f0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31489     <main+57>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba8316c          195572076              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff61bf40c0c     140695007661068        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x96bd2e8` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba8316c`. `r11` was `0x0` and is now `0x7ff61bf40c0c`. `rip` was `0x7ff61bd31484` and is now `0x7ff61bd31489`. The instruction is 5 bytes long (`e8 67 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 114, line 116: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff61bd31489 <main+57>:    lea    rcx,[rip+0x119bb0]        # 0x7ff61be4b040 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31490     <main+64>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4b040     140695006654528        r10 0xba8316c          195572076              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff61bf40c0c     140695007661068        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4b040` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff61be4b040`. `rip` was `0x7ff61bd31489` and is now `0x7ff61bd31490`. The instruction is 7 bytes long (`48 8d 0d b0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 114, line 117: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff61bd31490 <main+64>:    call   0x7ff61bd3304b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31495     <main+69>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x6e0070           7209072              * eflags 0x202              [ IF ]
* rcx 0x96bb524          158053668            * r10 0x1                1                      cs     0x33               51
* rdx 0xaa02520          178267424            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff61be4b040` and is now `0x96bb524`. `rdx` was `0x10000` and is now `0xaa02520`. `r9` was `0x0` and is now `0x6e0070`. `r10` was `0xba8316c` and is now `0x1`. `r11` was `0x7ff61bf40c0c` and is now `0x1`. `rip` was `0x7ff61bd31490` and is now `0x7ff61bd31495`. The instruction is 5 bytes long (`e8 b6 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 114, line 118: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff61bd31495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31497     <main+71>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x96bb524          158053668              r10 0x1                1                      cs     0x33               51
  rdx 0xaa02520          178267424              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff61bd31495` and is now `0x7ff61bd31497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 114, line 119: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff61bd31497 <main+71>:    je     0x7ff61bd315c7 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3149d     <main+77>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x96bb524          158053668              r10 0x1                1                      cs     0x33               51
  rdx 0xaa02520          178267424              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61bd31497` and is now `0x7ff61bd3149d`. The instruction is 6 bytes long (`0f 84 2a 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 114, line 120: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff61bd3149d <main+77>:    call   0x7ff61bd32570 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314a2     <main+82>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff61bec0ec8     140695007137480        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rcx` was `0x96bb524` and is now `0x84`. `rdx` was `0xaa02520` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff61bec0ec8`. `rip` was `0x7ff61bd3149d` and is now `0x7ff61bd314a2`. The instruction is 5 bytes long (`e8 ce 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 114, line 121: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff61bd314a2 <main+82>:    call   0x7ff61bd3354a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff61bd314a7     <main+87>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff61c041194     140695008711060        cs     0x33               51
* rdx 0x7ff61bd33342     140695005508418      * r11 0x7ff61c041014     140695008710676        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff61bd33342`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x6e0070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff61c041194`. `r11` was `0x7ff61bec0ec8` and is now `0x7ff61c041014`. `rip` was `0x7ff61bd314a2` and is now `0x7ff61bd314a7`. The instruction is 5 bytes long (`e8 a3 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 114, line 122: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff61bd314a7 <main+87>:    call   0x7ff61bd32d80 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff61bd314ac     <main+92>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x5ffd70           6290800              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v8_half = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v4_float = {0x0, 0xff0000, 0x0, 0xff000000}, v2_double = {0xff000000000000, 0xff00000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0xff00}, v4_int32 = {0x0, 0xff0000, 0x0, 0xff000000}, v2_int64 = {0xff000000000000, 0xff00000000000000}, uint128 = 0xff0000000000000000ff000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v8_half = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v4_float = {0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b}, v2_double = {0x5b5b5b5b5b5b5b5b, 0x5b5b5b5b5b5b5b5b}, v16_int8 = {0x5b <repeats 16 times>}, v8_int16 = {0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b, 0x5b5b}, v4_int32 = {0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b, 0x5b5b5b5b}, v2_int64 = {0x5b5b5b5b5b5b5b5b, 0x5b5b5b5b5b5b5b5b}, uint128 = 0x5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0xf000, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xf000, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0xbaadf000, 0x0, 0x0}, v2_double = {0xbaadf00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0xad, 0xba, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xf000, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0xbaadf000, 0x0, 0x0}, v2_int64 = {0xbaadf00000000000, 0x0}, uint128 = 0xbaadf00000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1c, 0x0, 0xf00d, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1c, 0x0, 0xf00d, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1c, 0xbaadf00d, 0x0, 0x0}, v2_double = {0xbaadf00d0000001c, 0x0}, v16_int8 = {0x1c, 0x0, 0x0, 0x0, 0xd, 0xf0, 0xad, 0xba, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1c, 0x0, 0xf00d, 0xbaad, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1c, 0xbaadf00d, 0x0, 0x0}, v2_int64 = {0xbaadf00d0000001c, 0x0}, uint128 = 0xbaadf00d0000001c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v4_float = {0xbaad0000, 0x1908, 0x4, 0x0}, v2_double = {0x1908baad0000, 0x4}, v16_int8 = {0x0, 0x0, 0xad, 0xba, 0x8, 0x19, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xbaad, 0x1908, 0x0, 0x4, 0x0, 0x0, 0x0}, v4_int32 = {0xbaad0000, 0x1908, 0x4, 0x0}, v2_int64 = {0x1908baad0000, 0x4}, uint128 = 0x400001908baad0000}
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x323041484345544f` and is now `0x0`. `rdx` was `0x7ff61bd33342` and is now `0xffffffff`. `r8` was `0x13` and is now `0x1`. `r9` was `0x80` and is now `0x5ffd70`. `r10` was `0x7ff61c041194` and is now `0xfefefefefefefeff`. `r11` was `0x7ff61c041014` and is now `0x8080808080808080`. `rip` was `0x7ff61bd314a7` and is now `0x7ff61bd314ac`. The instruction is 5 bytes long (`e8 d4 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 114, line 123: `call Load_Things`

*put things in place*

```text
(gdb) x/i $rip
=> 0x7ff61bd314ac <main+92>:    call   0x7ff61bd34019 <Load_Things>
(gdb) nexti
(gdb) info registers
* rax 0x9f               159                  * r8  0xffffffff         4294967295           * rip    0x7ff61bd314b1     <main+97>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x9f               159                  * eflags 0x202              [ IF ]
* rcx 0xe                14                   * r10 0x7ff61c053f08     140695008788232        cs     0x33               51
* rdx 0x2                2                    * r11 0xffffffff         4294967295             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x5` and is now `0x9f`. `rcx` was `0x0` and is now `0xe`. `rdx` was `0xffffffff` and is now `0x2`. `r8` was `0x1` and is now `0xffffffff`. `r9` was `0x5ffd70` and is now `0x9f`. `r10` was `0xfefefefefefefeff` and is now `0x7ff61c053f08`. `r11` was `0x8080808080808080` and is now `0xffffffff`. `rip` was `0x7ff61bd314ac` and is now `0x7ff61bd314b1`. The instruction is 5 bytes long (`e8 68 2b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 114, line 124: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x7ff61bd314b1 <main+97>:    call   0x7ff61bd3527b <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r8  0xab               171                  * rip    0x7ff61bd314b6     <main+102>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x6c               108                  * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7                7                      cs     0x33               51
* rdx 0x7ff61be63d50     140695006756176      * r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9f` and is now `0x100000000`. `rcx` was `0xe` and is now `0x3`. `rdx` was `0x2` and is now `0x7ff61be63d50`. `r8` was `0xffffffff` and is now `0xab`. `r9` was `0x9f` and is now `0x6c`. `r10` was `0x7ff61c053f08` and is now `0x7`. `r11` was `0xffffffff` and is now `0x7ff61c0b6728`. `rip` was `0x7ff61bd314b1` and is now `0x7ff61bd314b6`. The instruction is 5 bytes long (`e8 c5 3d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 114, line 125: `call Reset_Weapon`

*one pistol*

```text
(gdb) x/i $rip
=> 0x7ff61bd314b6 <main+102>:    call   0x7ff61bd35818 <Reset_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x100000000        4294967296             r8  0xab               171                  * rip    0x7ff61bd314bb     <main+107>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7                7                      cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x7ff61c0b6728     140695009191720        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Reset_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd314b6` and is now `0x7ff61bd314bb`. The instruction is 5 bytes long (`e8 5d 43 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 114, line 126: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x7ff61bd314bb <main+107>:    call   0x7ff61bd3381b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0xab               171                  * rip    0x7ff61bd314c0     <main+112>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                  * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                    * r10 0xaa02390          178267024              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176      * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x1`. `r10` was `0x7` and is now `0xaa02390`. `r11` was `0x7ff61c0b6728` and is now `0x15`. `rip` was `0x7ff61bd314bb` and is now `0x7ff61bd314c0`. The instruction is 5 bytes long (`e8 5b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 114, line 127: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff61bd314c0 <main+112>:    lea    rcx,[rip+0x11cefd]        # 0x7ff61be4e3c4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xab               171                  * rip    0x7ff61bd314c7     <main+119>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff61be4e3c4     140695006667716        r10 0xaa02390          178267024              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4e3c4` goes into `rcx`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff61be4e3c4`. `rip` was `0x7ff61bd314c0` and is now `0x7ff61bd314c7`. The instruction is 7 bytes long (`48 8d 0d fd ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 114, line 128: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x7ff61bd314c7 <main+119>:    call   0x7ff61bd33c78 <Drop_Body>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xab               171                  * rip    0x7ff61bd314cc     <main+124>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                  * eflags 0x202              [ IF ]
* rcx 0x96bc6f6          158058230            * r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x7ff61be4e3c4` and is now `0x96bc6f6`. `r10` was `0xaa02390` and is now `0xaa07280`. `rip` was `0x7ff61bd314c7` and is now `0x7ff61bd314cc`. The instruction is 5 bytes long (`e8 ac 27 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 114, line 129: `mov rax, [My_Place]`

*load X and Y at once*

```text
(gdb) x/i $rip
=> 0x7ff61bd314cc <main+124>:    mov    rax,QWORD PTR [rip+0x119b73]        # 0x7ff61be4b046 <My_Place>
(gdb) x/8xb 0x7ff61be4b046
0x7ff61be4b046 <My_Place>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43dc0000442f0000 4889783296561446912    r8  0xab               171                  * rip    0x7ff61bd314d3     <main+131>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x96bc6f6          158058230              r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/8xb 0x7ff61be4b046
0x7ff61be4b046 <My_Place>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4b046`. That is the place that we call `My_Place`. It copies 8 bytes from the memory at `[My_Place]` into `rax`. The number is `0x43dc0000442f0000`. Before, `rax` held `0`. That old number is gone now. The memory at `[My_Place]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x43dc0000442f0000`. `rip` was `0x7ff61bd314cc` and is now `0x7ff61bd314d3`. The instruction is 7 bytes long (`48 8b 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61be4b046` (`My_Place`): `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43dc0000442f0000`.

#### Step 25 of 114, line 130: `mov [Player+Body.x], rax`

*stand there*

```text
(gdb) x/i $rip
=> 0x7ff61bd314d3 <main+131>:    mov    QWORD PTR [rip+0x11ceea],rax        # 0x7ff61be4e3c4 <Player>
(gdb) x/8xb 0x7ff61be4e3c4
0x7ff61be4e3c4 <Player>:    0x00    0x00    0xc0    0x42    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43dc0000442f0000 4889783296561446912    r8  0xab               171                  * rip    0x7ff61bd314da     <main+138>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x96bc6f6          158058230              r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/8xb 0x7ff61be4e3c4
0x7ff61be4e3c4 <Player>:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4e3c4`. It copies 8 bytes from `rax` into the memory at `[Player+Body.x]`. The number is `0x43dc0000442f0000`. Before, the memory at `[Player+Body.x]` held `0x4340000042c00000`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff61bd314d3` and is now `0x7ff61bd314da`. The instruction is 7 bytes long (`48 89 05 ea ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff61be4e3c4` were `00 00 c0 42 00 00 40 43` and are now `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. As a number that is `0x43dc0000442f0000`.

#### Step 26 of 114, line 131: `mov eax, [My_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff61bd314da <main+138>:    mov    eax,DWORD PTR [rip+0x119b6e]        # 0x7ff61be4b04e <My_Angle>
(gdb) x/4xb 0x7ff61be4b04e
0x7ff61be4b04e <My_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0xab               171                  * rip    0x7ff61bd314e0     <main+144>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x96bc6f6          158058230              r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61be4b04e
0x7ff61be4b04e <My_Angle>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4b04e`. That is the place that we call `My_Angle`. It copies 4 bytes from the memory at `[My_Angle]` into `eax`. The number is `0`. Before, `eax` held `0x442f0000`. That old number is gone now. The memory at `[My_Angle]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x43dc0000442f0000` and is now `0x0`. `rip` was `0x7ff61bd314da` and is now `0x7ff61bd314e0`. The instruction is 6 bytes long (`8b 05 6e 9b 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61be4b04e` (`My_Angle`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 114, line 132: `mov [Player+Body.angle], eax`

*look there*

```text
(gdb) x/i $rip
=> 0x7ff61bd314e0 <main+144>:    mov    DWORD PTR [rip+0x11ceea],eax        # 0x7ff61be4e3d0 <Player+12>
(gdb) x/4xb 0x7ff61be4e3d0
0x7ff61be4e3d0 <Player+12>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xab               171                  * rip    0x7ff61bd314e6     <main+150>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x96bc6f6          158058230              r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61be4e3d0
0x7ff61be4e3d0 <Player+12>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61be4e3d0`. It copies 4 bytes from `eax` into the memory at `[Player+Body.angle]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff61bd314e0` and is now `0x7ff61bd314e6`. The instruction is 6 bytes long (`89 05 ea ce 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff61be4e3d0`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 114, line 133: `call Reset_Health`

*full health*

```text
(gdb) x/i $rip
=> 0x7ff61bd314e6 <main+150>:    call   0x7ff61bd32106 <Reset_Health>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0xab               171                  * rip    0x7ff61bd314eb     <main.main_Next>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x6c               108                    eflags 0x202              [ IF ]
  rcx 0x96bc6f6          158058230              r10 0xaa07280          178287232              cs     0x33               51
  rdx 0x7ff61be63d50     140695006756176        r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Reset_Health`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd314e6` and is now `0x7ff61bd314eb`. The instruction is 5 bytes long (`e8 1b 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 114, line 135: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff61bd314eb <main.main_Next>:    call   0x7ff61bd33895 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f0     <main.main_Next+5>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x96bc6f6` and is now `0x5ffdc0`. `rdx` was `0x7ff61be63d50` and is now `0x0`. `r8` was `0xab` and is now `0x7ffffffffffffffc`. `r9` was `0x6c` and is now `0x10000`. `r10` was `0xaa07280` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff61bd314eb` and is now `0x7ff61bd314f0`. The instruction is 5 bytes long (`e8 a5 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 114, line 136: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f0 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f2     <main.main_Next+7>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff61bd314f0` and is now `0x7ff61bd314f2`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 114, line 137: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f2 <main.main_Next+7>:    je     0x7ff61bd315c7 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314f8     <main.main_Next+13>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff61bd314f2` and is now `0x7ff61bd314f8`. The instruction is 6 bytes long (`0f 84 cf 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 114, line 138: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314f8 <main.main_Next+13>:    call   0x7ff61bd335fb <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd314fd     <main.main_Next+18>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x109              265                  * r10 0x7ff61be4b084     140695006654596        cs     0x33               51
* rdx 0x109              265                  * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x109`. `rdx` was `0x0` and is now `0x109`. `r10` was `0x0` and is now `0x7ff61be4b084`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff61bd314f8` and is now `0x7ff61bd314fd`. The instruction is 5 bytes long (`e8 fe 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 114, line 139: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x7ff61bd314fd <main.main_Next+18>:    call   0x7ff61bd336c5 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31502     <main.main_Next+23>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x44               68                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
* rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x44`. `rdx` was `0x109` and is now `0x44`. `rip` was `0x7ff61bd314fd` and is now `0x7ff61bd31502`. The instruction is 5 bytes long (`e8 c3 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 114, line 140: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff61bd31502 <main.main_Next+23>:    lea    rcx,[rip+0x11cebb]        # 0x7ff61be4e3c4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31509     <main.main_Next+30>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4e3c4` goes into `rcx`.
- **Registers:**  `rcx` was `0x44` and is now `0x7ff61be4e3c4`. `rip` was `0x7ff61bd31502` and is now `0x7ff61bd31509`. The instruction is 7 bytes long (`48 8d 0d bb ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 114, line 141: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x7ff61bd31509 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x317b0b]        # 0x7ff61c04901c <Move_X>
(gdb) x/4xb 0x7ff61c04901c
0x7ff61c04901c <Move_X>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31511     <main.main_Next+38>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61c04901c
0x7ff61c04901c <Move_X>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61c04901c`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff61bd31509` and is now `0x7ff61bd31511`. The instruction is 8 bytes long (`f3 0f 10 05 0b 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61c04901c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 36 of 114, line 142: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x7ff61bd31511 <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x317b07]        # 0x7ff61c049020 <Move_Y>
(gdb) x/4xb 0x7ff61c049020
0x7ff61c049020 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31519     <main.main_Next+46>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) x/4xb 0x7ff61c049020
0x7ff61c049020 <Move_Y>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff61c049020`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff61bd31511` and is now `0x7ff61bd31519`. The instruction is 8 bytes long (`f3 0f 10 0d 07 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff61c049020`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 114, line 143: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x7ff61bd31519 <main.main_Next+46>:    call   0x7ff61bd33b9a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3151e     <main.main_Next+51>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716      * r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x7ff61be4b084` and is now `0xaa07460`. `rip` was `0x7ff61bd31519` and is now `0x7ff61bd3151e`. The instruction is 5 bytes long (`e8 7c 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 114, line 144: `lea rcx, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x7ff61bd3151e <main.main_Next+51>:    lea    rcx,[rip+0x11ce9f]        # 0x7ff61be4e3c4 <Player>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31525     <main.main_Next+58>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff61be4e3c4` goes into `rcx`.
- **Registers:**  `rip` was `0x7ff61bd3151e` and is now `0x7ff61bd31525`. The instruction is 7 bytes long (`48 8d 0d 9f ce 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 114, line 145: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x7ff61bd31525 <main.main_Next+58>:    call   0x7ff61bd33c07 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3152a     <main.main_Next+63>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff61be4e3c4     140695006667716        r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd31525` and is now `0x7ff61bd3152a`. The instruction is 5 bytes long (`e8 dd 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 114, line 146: `mov ecx, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff61bd3152a <main.main_Next+63>:    mov    ecx,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3152f     <main.main_Next+68>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x45               69                     r10 0xaa07460          178287712              cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It puts the number 69 (in hex `0x45`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x1be4e3c4`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff61be4e3c4` and is now `0x45`. `rip` was `0x7ff61bd3152a` and is now `0x7ff61bd3152f`. The instruction is 5 bytes long (`b9 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 114, line 147: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff61bd3152f <main.main_Next+68>:    call   0x7ff61bd316d4 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31534     <main.main_Next+73>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                   * r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xaa07460` and is now `0x7ff61be4b084`. `rip` was `0x7ff61bd3152f` and is now `0x7ff61bd31534`. The instruction is 5 bytes long (`e8 a0 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 114, line 148: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff61bd31534 <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31536     <main.main_Next+75>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff61bd31534` and is now `0x7ff61bd31536`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 114, line 149: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff61bd31536 <main.main_Next+75>:    je     0x7ff61bd3153d <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3153d     <main.main_Doors>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff61bd31536` and is now `0x7ff61bd3153d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 114, line 152: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x7ff61bd3153d <main.main_Doors>:    call   0x7ff61bd31c87 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31542     <main.main_Doors+5>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x45               69                     r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff61bd3153d` and is now `0x7ff61bd31542`. The instruction is 5 bytes long (`e8 45 07 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 114, line 153: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x7ff61bd31542 <main.main_Doors+5>:    call   0x7ff61bd356df <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31547     <main.main_Doors+10>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ff61be4b084     140695006654596        cs     0x33               51
  rdx 0x44               68                     r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x45` and is now `0x0`. `rip` was `0x7ff61bd31542` and is now `0x7ff61bd31547`. The instruction is 5 bytes long (`e8 98 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 114, line 154: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x7ff61bd31547 <main.main_Doors+10>:    call   0x7ff61bd34397 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd3154c     <main.main_Doors+15>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x7ff61c0497c0     140695008745408      * r10 0x7ff61be4e65c     140695006668380        cs     0x33               51
* rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rcx` was `0x0` and is now `0x7ff61c0497c0`. `rdx` was `0x44` and is now `0x0`. `r10` was `0x7ff61be4b084` and is now `0x7ff61be4e65c`. `rip` was `0x7ff61bd31547` and is now `0x7ff61bd3154c`. The instruction is 5 bytes long (`e8 4b 2e 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 114, line 155: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x7ff61bd3154c <main.main_Doors+15>:    call   0x7ff61bd337bf <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31551     <main.main_Doors+20>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff61c0497c0     140695008745408        r10 0x7ff61be4e65c     140695006668380        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rip` was `0x7ff61bd3154c` and is now `0x7ff61bd31551`. The instruction is 5 bytes long (`e8 6e 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 114, line 156: `call Step_Enemies`

*the enemies live*

```text
(gdb) x/i $rip
=> 0x7ff61bd31551 <main.main_Doors+20>:    call   0x7ff61bd320bc <Step_Enemies>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff61bd31556     <main.main_Doors+25>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0xaa08060          178290784            * r10 0x0                0                      cs     0x33               51
* rdx 0x7ff61c0b676c     140695009191788      * r11 0xaa022e0          178266848              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x470a0000, 0x0, 0x0, 0x0}, v2_double = {0x470a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x470a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x470a0000, 0x0, 0x0, 0x0}, v2_int64 = {0x470a0000, 0x0}, uint128 = 0x470a0000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x48e42000, 0x0, 0x0, 0x0}, v2_double = {0x48e42000, 0x0}, v16_int8 = {0x0, 0x20, 0xe4, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0x2000, 0x48e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x48e42000, 0x0, 0x0, 0x0}, v2_int64 = {0x48e42000, 0x0}, uint128 = 0x48e42000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43740000, 0x0, 0x0, 0x0}, v2_double = {0x43740000, 0x0}, v16_int8 = {0x0, 0x0, 0x74, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4374, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43740000, 0x0, 0x0, 0x0}, v2_int64 = {0x43740000, 0x0}, uint128 = 0x43740000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44120000, 0x0, 0x0, 0x0}, v2_double = {0x44120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4412, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44120000, 0x0, 0x0, 0x0}, v2_int64 = {0x44120000, 0x0}, uint128 = 0x44120000}
```

- **What:** It calls a function that we did not write: `Step_Enemies`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff61c0497c0` and is now `0xaa08060`. `rdx` was `0x0` and is now `0x7ff61c0b676c`. `r10` was `0x7ff61be4e65c` and is now `0x0`. `r11` was `0x1` and is now `0xaa022e0`. `rip` was `0x7ff61bd31551` and is now `0x7ff61bd31556`. The instruction is 5 bytes long (`e8 66 0b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 114, line 157: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff61bd31556 <main.main_Doors+25>:    call   0x7ff61bd349e2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9666400          157705216            * rip    0x7ff61bd3155b     <main.main_Doors+30>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x96664c0          157705408              r10 0x0                0                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rcx` was `0xaa08060` and is now `0x96664c0`. `rdx` was `0x7ff61c0b676c` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9666400`. `r9` was `0x10000` and is now `0x0`. `r11` was `0xaa022e0` and is now `0x0`. `rip` was `0x7ff61bd31556` and is now `0x7ff61bd3155b`. The instruction is 5 bytes long (`e8 87 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 114, line 158: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff61bd3155b <main.main_Doors+30>:    call   0x7ff61bd32da4 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xaa010b0          178262192            * rip    0x7ff61bd31560     <main.main_Doors+35>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x0                0                      cs     0x33               51
* rdx 0x9827e90          159547024              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x96664c0` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0x9827e90`. `r8` was `0x9666400` and is now `0xaa010b0`. `rip` was `0x7ff61bd3155b` and is now `0x7ff61bd31560`. The instruction is 5 bytes long (`e8 44 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 114, line 159: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff61bd31560 <main.main_Doors+35>:    call   0x7ff61bd350a7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff61c0bb088     140695009210504      * r8  0x96aa7f0          157984752            * rip    0x7ff61bd31565     <main.main_Doors+40>
  rbx 0x7ff61c0c34d0     140695009244368      * r9  0x96aa7f0          157984752            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff61c0bb088`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x9827e90` and is now `0x0`. `r8` was `0xaa010b0` and is now `0x96aa7f0`. `r9` was `0x0` and is now `0x96aa7f0`. `r10` was `0x0` and is now `0x9730fd0`. `rip` was `0x7ff61bd31560` and is now `0x7ff61bd31565`. The instruction is 5 bytes long (`e8 42 3b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 114, line 160: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff61bd31565 <main.main_Doors+40>:    call   0x7ff61bd326ed <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff61c0bb088     140695009210504        r8  0x96aa7f0          157984752            * rip    0x7ff61bd3156a     <main.main_Doors+45>
  rbx 0x7ff61c0c34d0     140695009244368        r9  0x96aa7f0          157984752              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9730fd0          158535632              cs     0x33               51
* rdx 0x7ff61c0bb088     140695009210504      * r11 0x7ff61c0b6420     140695009190944        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8e30           7245360                es     0x2b               43
  rbp 0x7ff61c0c34d8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e89c0           7244224                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff61c0c34d0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff61c0c34d0
0x5ffe80:    0x0000000000000001    0x00007ff61bd310c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff61c0bb088`. `r11` was `0x0` and is now `0x7ff61c0b6420`. `rip` was `0x7ff61bd31565` and is now `0x7ff61bd3156a`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 52 of the 114 steps of `fight`.** You find all of them in the extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf).

The other steps follow in [Week 94a](../WEEK094/WEEK094a.md).

---

## More Programs

The extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf) shows the steps of the other programs of this chapter, too: `broken` (112), `crowd` (159), `fixed` (114), `immortal` (116), `slow` (134), `states` (110).

[Back to Week 93](WEEK093.md)
