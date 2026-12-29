# Week 85a: Every Line and Every Step in GDB

This is the second notebook of [Week 85](WEEK085.md), *Light and Shaders: A Program Inside the Graphics Card*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `light.asm`: the source code

```nasm
;
; FILE: light.asm
;
; DESCRIPTION:
; The map with light that gets weaker with the distance.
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
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Light", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through rooms with our own light.
;
; @details The shader runs once for every point of the window.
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
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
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
| 20       | `extern Eye`                    | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Angle`              | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 22       | `extern IsKeyDown`              | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 27       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 28       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 29       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 30       | `extern Set_View`               | `Set_View` is not in this file. The linker finds it in another file. |
| 31       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 32       | `extern Start_Light`            | `Start_Light` is not in this file. The linker finds it in another file. |
| 33       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 34       | `extern Step`                   | `Step` is not in this file. The linker finds it in a library. |
| 35       | `extern Stop_Light`             | `Stop_Light` is not in this file. The linker finds it in another file. |
| 36       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 37       | `extern To_Front`               | `To_Front` is not in this file. The linker finds it in a library. |
| 39       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 41       | `KEY_RIGHT equ 262`             | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `KEY_LEFT equ 263`              | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 43       | `KEY_UP equ 265`                | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 49       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 50       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 51       | `db "Light", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 53       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 55       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 57       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 58       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 59       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 60       | `Start_Eye:`                    | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 61       | `dd 600.0, 60.0, 56.0`          | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 62       | `dd 35.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 63       | `Turn_Speed:`                   | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 64       | `dd 90.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 65       | `Fly_Speed:`                    | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 66       | `dd 200.0`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 72       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 82       | `main:`                         | The function `main` begins here. What it does: Flies through rooms with our own light. |
| 83       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 84       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 85       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 87       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 89       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 91       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 93       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 94       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 96       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 97       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 98       | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 99       | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 100      | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 101      | `movups xmm0, [Start_Eye]`      | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 102      | `movups [Eye], xmm0`            | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 103      | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 104      | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 105      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 106      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 107      | `mov ecx, KEY_LEFT`             | It puts the number `KEY_LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 108      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 109      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 110      | `jz .main_Right`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 111      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 112      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 113      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 114      | `addss xmm1, xmm0`              | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 115      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 116      | `.main_Right:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 117      | `mov ecx, KEY_RIGHT`            | It puts the number `KEY_RIGHT` (that is 262) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 118      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 119      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 120      | `jz .main_Fly`                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 121      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 122      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 123      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 124      | `subss xmm1, xmm0`              | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 125      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 126      | `.main_Fly:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 127      | `mov ecx, KEY_UP`               | It puts the number `KEY_UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 128      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 129      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 130      | `jz .main_World`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 131      | `movss xmm2, [Fly_Speed]`       | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 132      | `mulss xmm2, [Step]`            | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 133      | `movss xmm0, [To_Front]`        | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 134      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `addss xmm0, [Eye]`             | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 136      | `movss [Eye], xmm0`             | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 137      | `movss xmm0, [To_Front+4]`      | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 138      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 139      | `addss xmm0, [Eye+4]`           | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 140      | `movss [Eye+4], xmm0`           | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 141      | `.main_World:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 142      | `call Set_View`                 | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 143      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 144      | `call Start_Light`              | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 145      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 146      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 147      | `call Stop_Light`               | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 148      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 149      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 150      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 151      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 152      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 153      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 154      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 155      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 156      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `light` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK085
PS> ..\engine\build.ps1 light
Built: light.exe
PS> gdb -q .\light.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6b9af1450 in main ()
(gdb) x/i $rip
=> 0x7ff6b9af1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 85 light
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 97, line 84: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b9e835d0     140697657685456        r8  0x6dfbe0           7207904              * rip    0x7ff6b9af1454     <main+4>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x6d9f48           7184200                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd0640dd4552c     229128147326252        cs     0x33               51
  rdx 0x6d8df0           7179760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6b9af1450` and is now `0x7ff6b9af1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 97, line 85: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff6b9c0b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b9e835d0     140697657685456        r8  0x6dfbe0           7207904              * rip    0x7ff6b9af145b     <main+11>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x6d9f48           7184200                eflags 0x206              [ PF IF ]
* rcx 0x7ff6b9c0b000     140697655095296        r10 0xd0640dd4552c     229128147326252        cs     0x33               51
  rdx 0x6d8df0           7179760                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b9c0b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6b9c0b000`. `rip` was `0x7ff6b9af1454` and is now `0x7ff6b9af145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 97, line 86: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6b9af145b <main+11>:    call   0x7ff6b9af3850 <Open_Screen>
(gdb) nexti
[New Thread 16456.0x527c]
[New Thread 16456.0x6380]
[New Thread 16456.0x4f40]
[New Thread 16456.0xc9c]
[Thread 16456.0xc9c exited with code 0]
[New Thread 16456.0x58c8]
[New Thread 16456.0x6bf8]
[New Thread 16456.0x5a14]
[New Thread 16456.0x64dc]
[Thread 16456.0x64dc exited with code 0]
[Thread 16456.0x58c8 exited with code 1]
[New Thread 16456.0x5830]
[New Thread 16456.0x43f4]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6b9af1460     <main+16>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x39, 0x2d, 0x73, 0x68, 0x61, 0x64, 0x65}, v8_half = {0x35, 0x39, 0x2d, 0x73, 0x68, 0x61, 0x64, 0x65}, v4_float = {0x390035, 0x73002d, 0x610068, 0x650064}, v2_double = {0x73002d00390035, 0x65006400610068}, v16_int8 = {0x35, 0x0, 0x39, 0x0, 0x2d, 0x0, 0x73, 0x0, 0x68, 0x0, 0x61, 0x0, 0x64, 0x0, 0x65, 0x0}, v8_int16 = {0x35, 0x39, 0x2d, 0x73, 0x68, 0x61, 0x64, 0x65}, v4_int32 = {0x390035, 0x73002d, 0x610068, 0x650064}, v2_int64 = {0x73002d00390035, 0x65006400610068}, uint128 = 0x650064006100680073002d00390035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b9e835d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6b9c0b000` and is now `0x3c`. `rdx` was `0x6d8df0` and is now `0x71c18690`. `r8` was `0x6dfbe0` and is now `0xe3830d20`. `r9` was `0x6d9f48` and is now `0xbeeb8da01859f727`. `r10` was `0xd0640dd4552c` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6b9af145b` and is now `0x7ff6b9af1460`. The instruction is 5 bytes long (`e8 f0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 97, line 87: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1460 <main+16>:    lea    rcx,[rip+0x119b9f]        # 0x7ff6b9c0b006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6b9af1467     <main+23>
  rbx 0x7ff6b9e83490     140697657685136        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff6b9c0b006     140697655095302        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b9c0b006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6b9c0b006`. `rip` was `0x7ff6b9af1460` and is now `0x7ff6b9af1467`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 97, line 88: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1467 <main+23>:    call   0x7ff6b9af4b0c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af146c     <main+28>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd17461          215053409            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff6b9c0b006` and is now `0xcd17461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6b9af1467` and is now `0x7ff6b9af146c`. The instruction is 5 bytes long (`e8 a0 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 97, line 89: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6b9af146c <main+28>:    lea    rcx,[rip+0x119ba9]        # 0x7ff6b9c0b01c <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1473     <main+35>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6b9c0b01c     140697655095324        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b9c0b01c` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd17461` and is now `0x7ff6b9c0b01c`. `rip` was `0x7ff6b9af146c` and is now `0x7ff6b9af1473`. The instruction is 7 bytes long (`48 8d 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 97, line 90: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1473 <main+35>:    call   0x7ff6b9af4b0c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1478     <main+40>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x1116e914         286714132              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6b9c0b01c` and is now `0x1116e914`. `rip` was `0x7ff6b9af1473` and is now `0x7ff6b9af1478`. The instruction is 5 bytes long (`e8 94 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 97, line 91: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1478 <main+40>:    lea    rcx,[rip+0x119bae]        # 0x7ff6b9c0b02d <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af147f     <main+47>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6b9c0b02d     140697655095341        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b9c0b02d` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x1116e914` and is now `0x7ff6b9c0b02d`. `rip` was `0x7ff6b9af1478` and is now `0x7ff6b9af147f`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 97, line 92: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6b9af147f <main+47>:    call   0x7ff6b9af4b0c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1484     <main+52>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xa9d5e18          178085400            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6b9c0b02d` and is now `0xa9d5e18`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff6b9af147f` and is now `0x7ff6b9af1484`. The instruction is 5 bytes long (`e8 88 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 97, line 93: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1484 <main+52>:    call   0x7ff6b9af30d0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1489     <main+57>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba4716c          195326316              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6b9d00bdc     140697656101852        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa9d5e18` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba4716c`. `r11` was `0x0` and is now `0x7ff6b9d00bdc`. `rip` was `0x7ff6b9af1484` and is now `0x7ff6b9af1489`. The instruction is 5 bytes long (`e8 47 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 97, line 94: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1489 <main+57>:    lea    rcx,[rip+0x119bae]        # 0x7ff6b9c0b03e <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1490     <main+64>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6b9c0b03e     140697655095358        r10 0xba4716c          195326316              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6b9d00bdc     140697656101852        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b9c0b03e` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff6b9c0b03e`. `rip` was `0x7ff6b9af1489` and is now `0x7ff6b9af1490`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 97, line 95: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1490 <main+64>:    call   0x7ff6b9af302b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1495     <main+69>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x6d0070           7143536              * eflags 0x202              [ IF ]
* rcx 0xa9d4054          178077780            * r10 0x1                1                      cs     0x33               51
* rdx 0xa9c2c60          178007136            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6b9c0b03e` and is now `0xa9d4054`. `rdx` was `0x10000` and is now `0xa9c2c60`. `r9` was `0x0` and is now `0x6d0070`. `r10` was `0xba4716c` and is now `0x1`. `r11` was `0x7ff6b9d00bdc` and is now `0x1`. `rip` was `0x7ff6b9af1490` and is now `0x7ff6b9af1495`. The instruction is 5 bytes long (`e8 96 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 97, line 96: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1497     <main+71>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x6d0070           7143536                eflags 0x202              [ IF ]
  rcx 0xa9d4054          178077780              r10 0x1                1                      cs     0x33               51
  rdx 0xa9c2c60          178007136              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af1495` and is now `0x7ff6b9af1497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 97, line 97: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1497 <main+71>:    je     0x7ff6b9af15ae <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af149d     <main+77>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x6d0070           7143536                eflags 0x202              [ IF ]
  rcx 0xa9d4054          178077780              r10 0x1                1                      cs     0x33               51
  rdx 0xa9c2c60          178007136              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af1497` and is now `0x7ff6b9af149d`. The instruction is 6 bytes long (`0f 84 11 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 97, line 98: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff6b9af149d <main+77>:    call   0x7ff6b9af2550 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14a2     <main+82>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x6d0070           7143536                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff6b9c80e98     140697655578264        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rcx` was `0xa9d4054` and is now `0x84`. `rdx` was `0xa9c2c60` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff6b9c80e98`. `rip` was `0x7ff6b9af149d` and is now `0x7ff6b9af14a2`. The instruction is 5 bytes long (`e8 ae 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 97, line 99: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14a2 <main+82>:    call   0x7ff6b9af352a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff6b9af14a7     <main+87>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff6b9e01164     140697657151844        cs     0x33               51
* rdx 0x7ff6b9af3322     140697653949218      * r11 0x7ff6b9e00fe4     140697657151460        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff6b9af3322`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x6d0070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff6b9e01164`. `r11` was `0x7ff6b9c80e98` and is now `0x7ff6b9e00fe4`. `rip` was `0x7ff6b9af14a2` and is now `0x7ff6b9af14a7`. The instruction is 5 bytes long (`e8 83 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 97, line 100: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14a7 <main+87>:    call   0x7ff6b9af2d60 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff6b9af14ac     <main+92>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x5ffd70           6290800              * eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x323041484345544f` and is now `0x0`. `rdx` was `0x7ff6b9af3322` and is now `0xffffffff`. `r8` was `0x13` and is now `0x1`. `r9` was `0x80` and is now `0x5ffd70`. `r10` was `0x7ff6b9e01164` and is now `0xfefefefefefefeff`. `r11` was `0x7ff6b9e00fe4` and is now `0x8080808080808080`. `rip` was `0x7ff6b9af14a7` and is now `0x7ff6b9af14ac`. The instruction is 5 bytes long (`e8 b4 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 97, line 101: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14ac <main+92>:    movups xmm0,XMMWORD PTR [rip+0x119b91]        # 0x7ff6b9c0b044 <Start_Eye>
(gdb) x/16xb 0x7ff6b9c0b044
0x7ff6b9c0b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6b9c0b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x1                1                    * rip    0x7ff6b9af14b3     <main+99>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x5ffd70           6290800                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/16xb 0x7ff6b9c0b044
0x7ff6b9c0b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6b9c0b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9c0b044`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6b9af14ac` and is now `0x7ff6b9af14b3`. The instruction is 7 bytes long (`0f 10 05 91 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9c0b044` (`Start_Eye`): `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first. Reading does not change them.

#### Step 19 of 97, line 102: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14b3 <main+99>:    movups XMMWORD PTR [rip+0x324e32],xmm0        # 0x7ff6b9e162ec <Eye>
(gdb) x/16xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6b9e162f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x1                1                    * rip    0x7ff6b9af14ba     <main.main_Next>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x5ffd70           6290800                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
  rdx 0xffffffff         4294967295             r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/16xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6b9e162f4 <Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6b9af14b3` and is now `0x7ff6b9af14ba`. The instruction is 7 bytes long (`0f 11 05 32 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b9e162ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first.

#### Step 20 of 97, line 104: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14ba <main.main_Next>:    call   0x7ff6b9af3875 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14bf     <main.main_Next+5>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rcx` was `0x0` and is now `0x5ffdc0`. `rdx` was `0xffffffff` and is now `0x0`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x5ffd70` and is now `0x10000`. `r10` was `0xfefefefefefefeff` and is now `0x0`. `r11` was `0x8080808080808080` and is now `0x246`. `rip` was `0x7ff6b9af14ba` and is now `0x7ff6b9af14bf`. The instruction is 5 bytes long (`e8 b6 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 97, line 105: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14bf <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14c1     <main.main_Next+7>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af14bf` and is now `0x7ff6b9af14c1`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 97, line 106: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14c1 <main.main_Next+7>:    je     0x7ff6b9af15ae <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14c7     <main.main_Next+13>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af14c1` and is now `0x7ff6b9af14c7`. The instruction is 6 bytes long (`0f 84 e7 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 97, line 107: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14c7 <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14cc     <main.main_Next+18>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6b9af14c7` and is now `0x7ff6b9af14cc`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 97, line 108: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14cc <main.main_Next+18>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14d1     <main.main_Next+23>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6b9c0b084`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff6b9af14cc` and is now `0x7ff6b9af14d1`. The instruction is 5 bytes long (`e8 b3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 97, line 109: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d1 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14d3     <main.main_Next+25>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af14d1` and is now `0x7ff6b9af14d3`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 97, line 110: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d3 <main.main_Next+25>:    je     0x7ff6b9af14f9 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14f9     <main.main_Right>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af14d3` and is now `0x7ff6b9af14f9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 97, line 117: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14f9 <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14fe     <main.main_Right+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6b9af14f9` and is now `0x7ff6b9af14fe`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 97, line 118: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14fe <main.main_Right+5>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1503     <main.main_Right+10>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af14fe` and is now `0x7ff6b9af1503`. The instruction is 5 bytes long (`e8 81 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 97, line 119: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1503 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1505     <main.main_Right+12>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af1503` and is now `0x7ff6b9af1505`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 97, line 120: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1505 <main.main_Right+12>:    je     0x7ff6b9af152b <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af152b     <main.main_Fly>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af1505` and is now `0x7ff6b9af152b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 97, line 127: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af152b <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1530     <main.main_Fly+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6b9af152b` and is now `0x7ff6b9af1530`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 97, line 128: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1530 <main.main_Fly+5>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1535     <main.main_Fly+10>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af1530` and is now `0x7ff6b9af1535`. The instruction is 5 bytes long (`e8 4f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 97, line 129: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1535 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1537     <main.main_Fly+12>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af1535` and is now `0x7ff6b9af1537`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 97, line 130: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1537 <main.main_Fly+12>:    je     0x7ff6b9af1581 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1581     <main.main_World>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af1537` and is now `0x7ff6b9af1581`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 97, line 142: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1581 <main.main_World>:    call   0x7ff6b9af45c0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1586     <main.main_World+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af1581` and is now `0x7ff6b9af1586`. The instruction is 5 bytes long (`e8 3a 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 97, line 143: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1586 <main.main_World+5>:    call   0x7ff6b9af49c2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9557080          156594304            * rip    0x7ff6b9af158b     <main.main_World+10>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9557140          156594496              r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x9557140`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9557080`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff6b9af1586` and is now `0x7ff6b9af158b`. The instruction is 5 bytes long (`e8 37 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 97, line 144: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6b9af158b <main.main_World+10>:    call   0x7ff6b9af2d84 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9c1920          178002208            * rip    0x7ff6b9af1590     <main.main_World+15>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
* rdx 0xaa094a0          178295968              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x9557140` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa094a0`. `r8` was `0x9557080` and is now `0xa9c1920`. `rip` was `0x7ff6b9af158b` and is now `0x7ff6b9af1590`. The instruction is 5 bytes long (`e8 f4 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 97, line 145: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1590 <main.main_World+15>:    call   0x7ff6b9af5087 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6b9e7b048     140697657651272      * r8  0x95a0ad0          156895952            * rip    0x7ff6b9af1595     <main.main_World+20>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x95a0ad0          156895952            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9627000          157446144              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff6b9e7b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa094a0` and is now `0x0`. `r8` was `0xa9c1920` and is now `0x95a0ad0`. `r9` was `0x0` and is now `0x95a0ad0`. `r10` was `0x7ff6b9c0b084` and is now `0x9627000`. `rip` was `0x7ff6b9af1590` and is now `0x7ff6b9af1595`. The instruction is 5 bytes long (`e8 f2 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 97, line 146: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1595 <main.main_World+20>:    call   0x7ff6b9af26cd <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6b9e7b048     140697657651272        r8  0x95a0ad0          156895952            * rip    0x7ff6b9af159a     <main.main_World+25>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x95a0ad0          156895952              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9627000          157446144              cs     0x33               51
* rdx 0x7ff6b9e7b048     140697657651272      * r11 0x7ff6b9e763f0     140697657631728        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff6b9e7b048`. `r11` was `0x0` and is now `0x7ff6b9e763f0`. `rip` was `0x7ff6b9af1595` and is now `0x7ff6b9af159a`. The instruction is 5 bytes long (`e8 33 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 97, line 147: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6b9af159a <main.main_World+25>:    call   0x7ff6b9af2d99 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9c1920          178002208            * rip    0x7ff6b9af159f     <main.main_World+30>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95147e0          156321760            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x0}, v2_double = {0xd08, 0x0}, v16_int8 = {0x8, 0xd, 0x0 <repeats 14 times>}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x0}, v2_int64 = {0xd08, 0x0}, uint128 = 0xd08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_double = {0x3f51b4243f51b424, 0x0}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0x24, 0xb4, 0x51, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_int64 = {0x3f51b4243f51b424, 0x0}, uint128 = 0x3f51b4243f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b9e7b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff6b9e7b048` and is now `0x95147e0`. `r8` was `0x95a0ad0` and is now `0xa9c1920`. `r9` was `0x95a0ad0` and is now `0x1405`. `r10` was `0x9627000` and is now `0x4`. `r11` was `0x7ff6b9e763f0` and is now `0x5ff9a0`. `rip` was `0x7ff6b9af159a` and is now `0x7ff6b9af159f`. The instruction is 5 bytes long (`e8 fa 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 97, line 148: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6b9af159f <main.main_World+30>:    call   0x7ff6b9af4a0e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x94fa240          156213824            * rip    0x7ff6b9af15a4     <main.main_World+35>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x94fc820          156223520              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x94fc820`. `rdx` was `0x95147e0` and is now `0x5ffe28`. `r8` was `0xa9c1920` and is now `0x94fa240`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff6b9af159f` and is now `0x7ff6b9af15a4`. The instruction is 5 bytes long (`e8 6a 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 97, line 149: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15a4 <main.main_World+35>:    call   0x7ff6b9af38b4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6b9af15a9     <main.main_World+40>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70e110           7397648              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x94fc820` and is now `0x70e110`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x94fa240` and is now `0x0`. `r10` was `0x4` and is now `0x7ffd1197a720`. `r11` was `0x0` and is now `0x3cf800`. `rip` was `0x7ff6b9af15a4` and is now `0x7ff6b9af15a9`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 97, line 150: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15a9 <main.main_World+40>:    jmp    0x7ff6b9af14ba <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b9af14ba     <main.main_Next>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70e110           7397648                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b9af15a9` and is now `0x7ff6b9af14ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 97, line 104: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14ba <main.main_Next>:    call   0x7ff6b9af3875 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14bf     <main.main_Next+5>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x70e110` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x7ffd1197a720` and is now `0x0`. `r11` was `0x3cf800` and is now `0x246`. `rip` was `0x7ff6b9af14ba` and is now `0x7ff6b9af14bf`. The instruction is 5 bytes long (`e8 b6 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 97, line 105: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14bf <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14c1     <main.main_Next+7>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af14bf` and is now `0x7ff6b9af14c1`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 97, line 106: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14c1 <main.main_Next+7>:    je     0x7ff6b9af15ae <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14c7     <main.main_Next+13>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af14c1` and is now `0x7ff6b9af14c7`. The instruction is 6 bytes long (`0f 84 e7 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 97, line 107: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14c7 <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14cc     <main.main_Next+18>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6b9af14c7` and is now `0x7ff6b9af14cc`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 97, line 108: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14cc <main.main_Next+18>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14d1     <main.main_Next+23>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6b9c0b084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff6b9af14cc` and is now `0x7ff6b9af14d1`. The instruction is 5 bytes long (`e8 b3 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 97, line 109: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d1 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14d3     <main.main_Next+25>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af14d1` and is now `0x7ff6b9af14d3`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 97, line 110: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d3 <main.main_Next+25>:    je     0x7ff6b9af14f9 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14f9     <main.main_Right>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af14d3` and is now `0x7ff6b9af14f9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 97, line 117: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14f9 <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14fe     <main.main_Right+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6b9af14f9` and is now `0x7ff6b9af14fe`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 97, line 118: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14fe <main.main_Right+5>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1503     <main.main_Right+10>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af14fe` and is now `0x7ff6b9af1503`. The instruction is 5 bytes long (`e8 81 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 97, line 119: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1503 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1505     <main.main_Right+12>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af1503` and is now `0x7ff6b9af1505`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 97, line 120: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1505 <main.main_Right+12>:    je     0x7ff6b9af152b <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af152b     <main.main_Fly>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af1505` and is now `0x7ff6b9af152b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 97, line 127: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6b9af152b <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1530     <main.main_Fly+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6b9af152b` and is now `0x7ff6b9af1530`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 97, line 128: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1530 <main.main_Fly+5>:    call   0x7ff6b9af1684 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1535     <main.main_Fly+10>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af1530` and is now `0x7ff6b9af1535`. The instruction is 5 bytes long (`e8 4f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 97, line 129: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1535 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1537     <main.main_Fly+12>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af1535` and is now `0x7ff6b9af1537`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 97, line 130: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1537 <main.main_Fly+12>:    je     0x7ff6b9af1581 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1581     <main.main_World>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af1537` and is now `0x7ff6b9af1581`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 97, line 142: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1581 <main.main_World>:    call   0x7ff6b9af45c0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1586     <main.main_World+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b9af1581` and is now `0x7ff6b9af1586`. The instruction is 5 bytes long (`e8 3a 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 97, line 143: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1586 <main.main_World+5>:    call   0x7ff6b9af49c2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x94fa240          156213824            * rip    0x7ff6b9af158b     <main.main_World+10>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x94fa300          156214016              r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x94fa300`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x94fa240`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff6b9af1586` and is now `0x7ff6b9af158b`. The instruction is 5 bytes long (`e8 37 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 97, line 144: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6b9af158b <main.main_World+10>:    call   0x7ff6b9af2d84 <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0xa9c1920          178002208            * rip    0x7ff6b9af1590     <main.main_World+15>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7                7                      r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
* rdx 0xaa094a0          178295968              r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x94fa300` and is now `0x7`. `rdx` was `0x5ffe28` and is now `0xaa094a0`. `r8` was `0x94fa240` and is now `0xa9c1920`. `rip` was `0x7ff6b9af158b` and is now `0x7ff6b9af1590`. The instruction is 5 bytes long (`e8 f4 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 97, line 145: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1590 <main.main_World+15>:    call   0x7ff6b9af5087 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6b9e7b048     140697657651272      * r8  0x95a0ad0          156895952            * rip    0x7ff6b9af1595     <main.main_World+20>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x95a0ad0          156895952            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x9627000          157446144              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x5` and is now `0x7ff6b9e7b048`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0xaa094a0` and is now `0x0`. `r8` was `0xa9c1920` and is now `0x95a0ad0`. `r9` was `0x0` and is now `0x95a0ad0`. `r10` was `0x7ff6b9c0b084` and is now `0x9627000`. `rip` was `0x7ff6b9af1590` and is now `0x7ff6b9af1595`. The instruction is 5 bytes long (`e8 f2 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 97, line 146: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1595 <main.main_World+20>:    call   0x7ff6b9af26cd <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6b9e7b048     140697657651272        r8  0x95a0ad0          156895952            * rip    0x7ff6b9af159a     <main.main_World+25>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x95a0ad0          156895952              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x9627000          157446144              cs     0x33               51
* rdx 0x7ff6b9e7b048     140697657651272      * r11 0x7ff6b9e763f0     140697657631728        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rdx` was `0x0` and is now `0x7ff6b9e7b048`. `r11` was `0x0` and is now `0x7ff6b9e763f0`. `rip` was `0x7ff6b9af1595` and is now `0x7ff6b9af159a`. The instruction is 5 bytes long (`e8 33 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 97, line 147: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x7ff6b9af159a <main.main_World+25>:    call   0x7ff6b9af2d99 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0xa9c1920          178002208            * rip    0x7ff6b9af159f     <main.main_World+30>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x1405             5125                 * eflags 0x206              [ PF IF ]
* rcx 0x7                7                    * r10 0x4                4                      cs     0x33               51
* rdx 0x95147e0          156321760            * r11 0x5ff9a0           6289824                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v8_half = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_float = {0xd08, 0x0, 0x0, 0x7ffd}, v2_double = {0xd08, 0x7ffd00000000}, v16_int8 = {0x8, 0xd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0x7f, 0x0, 0x0}, v8_int16 = {0xd08, 0x0, 0x0, 0x0, 0x0, 0x0, 0x7ffd, 0x0}, v4_int32 = {0xd08, 0x0, 0x0, 0x7ffd}, v2_int64 = {0xd08, 0x7ffd00000000}, uint128 = 0x7ffd000000000000000000000d08}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_double = {0x3f51b4243f51b424, 0x0}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0x24, 0xb4, 0x51, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_int64 = {0x3f51b4243f51b424, 0x0}, uint128 = 0x3f51b4243f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b9e7b048` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x7ff6b9e7b048` and is now `0x95147e0`. `r8` was `0x95a0ad0` and is now `0xa9c1920`. `r9` was `0x95a0ad0` and is now `0x1405`. `r10` was `0x9627000` and is now `0x4`. `r11` was `0x7ff6b9e763f0` and is now `0x5ff9a0`. `rip` was `0x7ff6b9af159a` and is now `0x7ff6b9af159f`. The instruction is 5 bytes long (`e8 fa 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 97, line 148: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6b9af159f <main.main_World+30>:    call   0x7ff6b9af4a0e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9557080          156594304            * rip    0x7ff6b9af15a4     <main.main_World+35>
  rbx 0x7ff6b9e83490     140697657685136      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9559660          156604000              r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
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
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7` and is now `0x9559660`. `rdx` was `0x95147e0` and is now `0x5ffe28`. `r8` was `0xa9c1920` and is now `0x9557080`. `r9` was `0x1405` and is now `0x0`. `r11` was `0x5ff9a0` and is now `0x0`. `rip` was `0x7ff6b9af159f` and is now `0x7ff6b9af15a4`. The instruction is 5 bytes long (`e8 6a 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 97, line 149: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15a4 <main.main_World+35>:    call   0x7ff6b9af38b4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6b9af15a9     <main.main_World+40>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70e110           7397648              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xbc6a, 0x9374, 0x418, 0x3ff6, 0xbc6a, 0x9374, 0x418, 0x3ff6}, v8_half = {0xbc6a, 0x9374, 0x418, 0x3ff6, 0xbc6a, 0x9374, 0x418, 0x3ff6}, v4_float = {0x9374bc6a, 0x3ff60418, 0x9374bc6a, 0x3ff60418}, v2_double = {0x3ff604189374bc6a, 0x3ff604189374bc6a}, v16_int8 = {0x6a, 0xbc, 0x74, 0x93, 0x18, 0x4, 0xf6, 0x3f, 0x6a, 0xbc, 0x74, 0x93, 0x18, 0x4, 0xf6, 0x3f}, v8_int16 = {0xbc6a, 0x9374, 0x418, 0x3ff6, 0xbc6a, 0x9374, 0x418, 0x3ff6}, v4_int32 = {0x9374bc6a, 0x3ff60418, 0x9374bc6a, 0x3ff60418}, v2_int64 = {0x3ff604189374bc6a, 0x3ff604189374bc6a}, uint128 = 0x3ff604189374bc6a3ff604189374bc6a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5868, 0xe69d, 0xd32e, 0x3fc9, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5868, 0xe69d, 0xd32e, 0x3fc9, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xe69d5868, 0x3fc9d32e, 0x0, 0x0}, v2_double = {0x3fc9d32ee69d5868, 0x0}, v16_int8 = {0x68, 0x58, 0x9d, 0xe6, 0x2e, 0xd3, 0xc9, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5868, 0xe69d, 0xd32e, 0x3fc9, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xe69d5868, 0x3fc9d32e, 0x0, 0x0}, v2_int64 = {0x3fc9d32ee69d5868, 0x0}, uint128 = 0x3fc9d32ee69d5868}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9559660` and is now `0x70e110`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9557080` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x0` and is now `0x3cf800`. `rip` was `0x7ff6b9af15a4` and is now `0x7ff6b9af15a9`. The instruction is 5 bytes long (`e8 0b 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 97, line 150: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15a9 <main.main_World+40>:    jmp    0x7ff6b9af14ba <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b9af14ba     <main.main_Next>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70e110           7397648                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b9af15a9` and is now `0x7ff6b9af14ba`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 97, line 104: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6b9af14ba <main.main_Next>:    call   0x7ff6b9af3875 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6b9af14bf     <main.main_Next+5>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70e110           7397648              * r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x1` and is now `0x3`. `rip` was `0x7ff6b9af14ba` and is now `0x7ff6b9af14bf`. The instruction is 5 bytes long (`e8 b6 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 97, line 105: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14bf <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6b9af14c1     <main.main_Next+7>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x70e110           7397648                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b9af14bf` and is now `0x7ff6b9af14c1`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 97, line 106: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14c1 <main.main_Next+7>:    je     0x7ff6b9af15ae <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6b9af15ae     <main.main_Close>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x70e110           7397648                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x3cf800           3995648                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b9af14c1` and is now `0x7ff6b9af15ae`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 97, line 152: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15ae <main.main_Close>:    call   0x7ff6b9af38c2 <Close_Screen>
(gdb) nexti
[Thread 16456.0x43f4 exited with code 0]
[Thread 16456.0x5830 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af15b3     <main.main_Pop_Regi…
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6b9c24aa3     140697655200419        cs     0x33               51
* rdx 0x7ff6b9c24aa3     140697655200419      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x70e110` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6b9c24aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x3` and is now `0x7ff6b9c24aa3`. `r11` was `0x3cf800` and is now `0x246`. `rip` was `0x7ff6b9af15ae` and is now `0x7ff6b9af15b3`. The instruction is 5 bytes long (`e8 0f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 97, line 154: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15b3 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af15b5     <main.main_Pop_Regi…
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6b9c24aa3     140697655200419        cs     0x33               51
  rdx 0x7ff6b9c24aa3     140697655200419        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6b9af15b3` and is now `0x7ff6b9af15b5`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 97, line 155: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15b5 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af15b9     <main.main_Pop_Regi…
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6b9c24aa3     140697655200419        cs     0x33               51
  rdx 0x7ff6b9c24aa3     140697655200419        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6b9af10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6b9c081c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6b9af15b5` and is now `0x7ff6b9af15b9`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 74 of 97, line 156: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6b9af15b9 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af10c9     <__tmainCRTStartup+…
  rbx 0x7ff6b9e83490     140697657685136        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6b9c24aa3     140697655200419        cs     0x33               51
  rdx 0x7ff6b9c24aa3     140697655200419        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8df0           7179760                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d8980           7178624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b9c081c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b9af10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6b9af15b9` and is now `0x7ff6b9af10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 af b9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+131
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 75 of 97, line 110: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d3 <main.main_Next+25>:    je     0x7ff6b9af14f9 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14d5     <main.main_Next+27>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af14d3` and is now `0x7ff6b9af14d5`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 97, line 111: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14d5 <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x119b77]        # 0x7ff6b9c0b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6b9c0b054
0x7ff6b9c0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14dd     <main.main_Next+35>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9c0b054
0x7ff6b9c0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9c0b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af14d5` and is now `0x7ff6b9af14dd`. The instruction is 8 bytes long (`f3 0f 10 05 77 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9c0b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 77 of 97, line 112: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14dd <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x317b2b]        # 0x7ff6b9e09010 <Step>
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14e5     <main.main_Next+43>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e09010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af14dd` and is now `0x7ff6b9af14e5`. The instruction is 8 bytes long (`f3 0f 59 05 2b 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e09010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 78 of 97, line 113: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14e5 <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x324e0b]        # 0x7ff6b9e162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14ed     <main.main_Next+51>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af14e5` and is now `0x7ff6b9af14ed`. The instruction is 8 bytes long (`f3 0f 10 0d 0b 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e162f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 79 of 97, line 114: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14ed <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14f1     <main.main_Next+55>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** It calculates with the lowest float of each register: 35 + 1.5 = 36.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af14ed` and is now `0x7ff6b9af14f1`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 97, line 115: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af14f1 <main.main_Next+55>:    movss  DWORD PTR [rip+0x324dff],xmm1        # 0x7ff6b9e162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af14f9     <main.main_Right>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738df0           7572976                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738980           7571840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x12    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 36.5.
- **Registers:**  `rip` was `0x7ff6b9af14f1` and is now `0x7ff6b9af14f9`. The instruction is 8 bytes long (`f3 0f 11 0d ff 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b9e162f8` were `00 00 0c 42` and are now `00 00 12 42`. The lowest byte stands first. As a float that is 36.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+181
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 81 of 97, line 120: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1505 <main.main_Right+12>:    je     0x7ff6b9af152b <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1507     <main.main_Right+14>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af1505` and is now `0x7ff6b9af1507`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 97, line 121: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1507 <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x119b45]        # 0x7ff6b9c0b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6b9c0b054
0x7ff6b9c0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af150f     <main.main_Right+22>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9c0b054
0x7ff6b9c0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9c0b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af1507` and is now `0x7ff6b9af150f`. The instruction is 8 bytes long (`f3 0f 10 05 45 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9c0b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 83 of 97, line 122: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af150f <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x317af9]        # 0x7ff6b9e09010 <Step>
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1517     <main.main_Right+30>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e09010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af150f` and is now `0x7ff6b9af1517`. The instruction is 8 bytes long (`f3 0f 59 05 f9 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e09010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 84 of 97, line 123: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1517 <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x324dd9]        # 0x7ff6b9e162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af151f     <main.main_Right+38>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af1517` and is now `0x7ff6b9af151f`. The instruction is 8 bytes long (`f3 0f 10 0d d9 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e162f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 85 of 97, line 124: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x7ff6b9af151f <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1523     <main.main_Right+42>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** It calculates with the lowest float of each register: 35 − 1.5 = 33.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af151f` and is now `0x7ff6b9af1523`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 97, line 125: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1523 <main.main_Right+42>:    movss  DWORD PTR [rip+0x324dcd],xmm1        # 0x7ff6b9e162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af152b     <main.main_Fly>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x718df0           7441904                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x718980           7440768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f8
0x7ff6b9e162f8 <Eye_Angle>:    0x00    0x00    0x06    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 33.5.
- **Registers:**  `rip` was `0x7ff6b9af1523` and is now `0x7ff6b9af152b`. The instruction is 8 bytes long (`f3 0f 11 0d cd 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6b9e162f8` were `00 00 0c 42` and are now `00 00 06 42`. The lowest byte stands first. As a float that is 33.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+231
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 87 of 97, line 130: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1537 <main.main_Fly+12>:    je     0x7ff6b9af1581 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1539     <main.main_Fly+14>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b9af1537` and is now `0x7ff6b9af1539`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 97, line 131: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1539 <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x119b17]        # 0x7ff6b9c0b058 <Fly_Speed>
(gdb) x/4xb 0x7ff6b9c0b058
0x7ff6b9c0b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1541     <main.main_Fly+22>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9c0b058
0x7ff6b9c0b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9c0b058`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af1539` and is now `0x7ff6b9af1541`. The instruction is 8 bytes long (`f3 0f 10 15 17 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9c0b058` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 89 of 97, line 132: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1541 <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x317ac7]        # 0x7ff6b9e09010 <Step>
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1549     <main.main_Fly+30>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e09010
0x7ff6b9e09010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e09010`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af1541` and is now `0x7ff6b9af1549`. The instruction is 8 bytes long (`f3 0f 59 15 c7 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e09010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 90 of 97, line 133: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1549 <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x324dc7]        # 0x7ff6b9e16318 <To_Front>
(gdb) x/4xb 0x7ff6b9e16318
0x7ff6b9e16318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1551     <main.main_Fly+38>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e16318
0x7ff6b9e16318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e16318`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af1549` and is now `0x7ff6b9af1551`. The instruction is 8 bytes long (`f3 0f 10 05 c7 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e16318`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 91 of 97, line 134: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1551 <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1555     <main.main_Fly+42>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af1551` and is now `0x7ff6b9af1555`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 97, line 135: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1555 <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x324d8f]        # 0x7ff6b9e162ec <Eye>
(gdb) x/4xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af155d     <main.main_Fly+50>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162ec`. It calculates with the lowest float of each register: 0 + 600 = 600. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af1555` and is now `0x7ff6b9af155d`. The instruction is 8 bytes long (`f3 0f 58 05 8f 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e162ec`: `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 93 of 97, line 136: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af155d <main.main_Fly+50>:    movss  DWORD PTR [rip+0x324d87],xmm0        # 0x7ff6b9e162ec <Eye>
(gdb) x/4xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1565     <main.main_Fly+58>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162ec
0x7ff6b9e162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 600.
- **Registers:**  `rip` was `0x7ff6b9af155d` and is now `0x7ff6b9af1565`. The instruction is 8 bytes long (`f3 0f 11 05 87 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6b9e162ec`: `00 00 16 44`. The same bytes stood there before, so nothing looks different.

#### Step 94 of 97, line 137: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1565 <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x324daf]        # 0x7ff6b9e1631c <To_Front+4>
(gdb) x/4xb 0x7ff6b9e1631c
0x7ff6b9e1631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af156d     <main.main_Fly+66>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e1631c
0x7ff6b9e1631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e1631c`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6b9af1565` and is now `0x7ff6b9af156d`. The instruction is 8 bytes long (`f3 0f 10 05 af 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e1631c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 95 of 97, line 138: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6b9af156d <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1571     <main.main_Fly+70>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af156d` and is now `0x7ff6b9af1571`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 97, line 139: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1571 <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x324d77]        # 0x7ff6b9e162f0 <Eye+4>
(gdb) x/4xb 0x7ff6b9e162f0
0x7ff6b9e162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1579     <main.main_Fly+78>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f0
0x7ff6b9e162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f0`. It calculates with the lowest float of each register: 0 + 60 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6b9af1571` and is now `0x7ff6b9af1579`. The instruction is 8 bytes long (`f3 0f 58 05 77 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6b9e162f0`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 97 of 97, line 140: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6b9af1579 <main.main_Fly+78>:    movss  DWORD PTR [rip+0x324d6f],xmm0        # 0x7ff6b9e162f0 <Eye+4>
(gdb) x/4xb 0x7ff6b9e162f0
0x7ff6b9e162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b9af1581     <main.main_World>
  rbx 0x7ff6b9e83490     140697657685136        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6b9c0b084     140697655095428        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x678df0           6786544                es     0x2b               43
  rbp 0x7ff6b9e83498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678980           6785408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6b9e83490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b9e83490
0x5ffe80:    0x0000000000000001    0x00007ff6b9af10c9
(gdb) x/4xb 0x7ff6b9e162f0
0x7ff6b9e162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6b9e162f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 60.
- **Registers:**  `rip` was `0x7ff6b9af1579` and is now `0x7ff6b9af1581`. The instruction is 8 bytes long (`f3 0f 11 05 6f 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6b9e162f0`: `00 00 70 42`. The same bytes stood there before, so nothing looks different.

---

## More Programs

The extra book [59-shaders.pdf](../textbook/steps/59-shaders.pdf) shows the steps of the other programs of this chapter, too: `broken` (102), `fixed` (102), `fog` (102), `lamp` (114), `night` (102), `poster` (102).

[Back to Week 85](WEEK085.md)
